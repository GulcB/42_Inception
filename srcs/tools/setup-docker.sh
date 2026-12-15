#!/bin/sh

set -eu

HOST_LOGIN="${1:-}"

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

echo "Error: Docker storage is not configured correctly." >&2
echo "Current:  $CURRENT_ROOT" >&2
echo "Expected: $DATA_ROOT" >&2

exit 1