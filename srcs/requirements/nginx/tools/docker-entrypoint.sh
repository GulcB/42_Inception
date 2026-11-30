#!/bin/sh
set -eu

if [ "${1:-}" = "nginx" ]; then
    : "${DOMAIN_NAME:?DOMAIN_NAME is required}"

    case "$DOMAIN_NAME" in
        *[!a-zA-Z0-9.-]*|"")
            echo "Invalid DOMAIN_NAME" >&2
            exit 1
            ;;
    esac

    envsubst '${DOMAIN_NAME}' \
        < /etc/nginx/templates/wordpress.conf.template \
        > /etc/nginx/conf.d/wordpress.conf

    install -d -m 0700 /etc/nginx/tls

    if [ ! -f /etc/nginx/tls/server.key ] ||
       [ ! -f /etc/nginx/tls/server.crt ]; then

        echo "Generating local TLS certificate..."

        umask 077

        openssl req \
            -x509 \
            -nodes \
            -newkey rsa:2048 \
            -sha256 \
            -days 365 \
            -keyout /etc/nginx/tls/server.key \
            -out /etc/nginx/tls/server.crt \
            -subj "/CN=$DOMAIN_NAME" \
            -addext "subjectAltName=DNS:$DOMAIN_NAME"
    fi

    chmod 0600 /etc/nginx/tls/server.key
fi

exec "$@"