#!/bin/sh

set -eu

HOST_LOGIN="${1:-}"

MODE="${2:-check}"

case "$MODE" in
    check|setup)
        ;;
    *)
        echo "Error: Invalid mode: $MODE" >&2
        exit 1
        ;;
esac

if [ -z "$HOST_LOGIN" ] || [ "$HOST_LOGIN" != "$(id -un)" ]; then
    echo "Error: HOST_LOGIN must match the VM user." >&2
    exit 1
fi

DATA_ROOT="/home/$HOST_LOGIN/data/docker"
CURRENT_ROOT="$(sudo docker info --format '{{.DockerRootDir}}')"

if [ "$CURRENT_ROOT" = "$DATA_ROOT" ]; then
    echo "Docker storage is already configured: $DATA_ROOT"
    exit 0
fi

if [ "$MODE" = "check" ]; then
    echo "Error: Docker storage is not configured correctly." >&2
    echo "Current:  $CURRENT_ROOT" >&2
    echo "Expected: $DATA_ROOT" >&2
    echo "Run 'make setup' to configure Docker storage." >&2
    exit 1
fi

echo "Checking existing Docker resources..."

CONTAINERS="$(sudo docker ps -aq)"
IMAGES="$(sudo docker image ls -aq)"
VOLUMES="$(sudo docker volume ls -q)"
NETWORKS="$(sudo docker network ls --filter type=custom -q)"

if [ -n "$CONTAINERS" ] || \
   [ -n "$IMAGES" ] || \
   [ -n "$VOLUMES" ] || \
   [ -n "$NETWORKS" ]; then
    echo "Error: Existing Docker resources detected." >&2
    echo "Automatic storage migration is not allowed." >&2
    exit 1
fi

if sudo test -e "$DATA_ROOT"; then
    echo "Error: Target Docker storage directory already exists." >&2
    echo "Inspect it manually before changing data-root." >&2
    exit 1
fi

echo "Docker storage requires initial configuration."
echo "Current:  $CURRENT_ROOT"
echo "Expected: $DATA_ROOT"


CONFIG_FILE="/etc/docker/daemon.json"

BACKUP_FILE="${CONFIG_FILE}.inception.bak"
HAD_CONFIG=0

if sudo test -f "$CONFIG_FILE"; then
    HAD_CONFIG=1
fi

if sudo test -e "$BACKUP_FILE" || sudo test -L "$BACKUP_FILE"; then
    echo "Error: Existing configuration backup requires manual review." >&2
    exit 1
fi

rollback() {
    echo "Restoring previous Docker configuration..." >&2

    if [ "$HAD_CONFIG" -eq 1 ]; then
        sudo mv "$BACKUP_FILE" "$CONFIG_FILE" || return 1
    else
        sudo rm -f "$CONFIG_FILE" || return 1
    fi

    sudo systemctl restart docker || return 1

    echo "Previous Docker configuration restored."
}

sudo python3 - "$CONFIG_FILE" "$DATA_ROOT" <<'PY'
import json
import os
import subprocess
import sys
import tempfile

config_file = sys.argv[1]
data_root = sys.argv[2]

if os.path.islink(config_file):
    sys.exit("Error: daemon.json must not be a symbolic link.")

exists = os.path.exists(config_file)

if exists:
    with open(config_file, "r", encoding="utf-8") as file:
        config = json.load(file)
else:
    config = {}

if not isinstance(config, dict):
    sys.exit("Error: Invalid Docker daemon configuration.")

if "data-root" in config:
    sys.exit("Error: Existing data-root requires manual review.")

config["data-root"] = data_root

directory = os.path.dirname(config_file)
os.makedirs(directory, exist_ok=True)

fd, temp_path = tempfile.mkstemp(
    prefix=".daemon-",
    suffix=".json",
    dir=directory
)

try:
    with os.fdopen(fd, "w", encoding="utf-8") as file:
        json.dump(config, file, indent=2)
        file.write("\n")

    subprocess.run(
        ["dockerd", "--validate", "--config-file", temp_path],
        check=True
    )

    if exists:
        import shutil
        shutil.copy2(config_file, config_file + ".inception.bak")

    os.chmod(temp_path, 0o644)
    os.replace(temp_path, config_file)

finally:
    if os.path.exists(temp_path):
        os.unlink(temp_path)
PY


if ! sudo systemctl restart docker; then
    echo "Error: Docker restart failed." >&2

    if ! rollback; then
        echo "Error: Rollback failed. Manual recovery required." >&2
    fi

    exit 1
fi

if ! CURRENT_ROOT="$(sudo docker info --format '{{.DockerRootDir}}')"; then
    echo "Error: Cannot connect to Docker after restart." >&2

    if ! rollback; then
        echo "Error: Rollback failed. Manual recovery required." >&2
    fi

    exit 1
fi

if [ "$CURRENT_ROOT" != "$DATA_ROOT" ]; then
    echo "Error: Docker storage verification failed." >&2

    if ! rollback; then
        echo "Error: Rollback failed. Manual recovery required." >&2
    fi

    exit 1
fi

echo "Docker storage configured successfully: $DATA_ROOT"
