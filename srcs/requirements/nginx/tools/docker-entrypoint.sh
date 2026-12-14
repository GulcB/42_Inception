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

    HTTPS_PORT="${HTTPS_PORT:-443}"

    case "$HTTPS_PORT" in
        *[!0-9]*|"")
            echo "Invalid HTTPS_PORT" >&2
            exit 1
            ;;
    esac

    if [ "$HTTPS_PORT" -lt 1 ] || [ "$HTTPS_PORT" -gt 65535 ]; then
        echo "HTTPS_PORT out of range" >&2
        exit 1
    fi

    if [ "$HTTPS_PORT" = "443" ]; then
        PUBLIC_HOST="$DOMAIN_NAME"
    else
        PUBLIC_HOST="$DOMAIN_NAME:$HTTPS_PORT"
    fi

    export HTTPS_PORT PUBLIC_HOST

    envsubst '${DOMAIN_NAME} ${HTTPS_PORT} ${PUBLIC_HOST}' \
        < /etc/nginx/templates/wordpress.conf.template \
        > /etc/nginx/conf.d/wordpress.conf

    sed \
        -e "s/^\(fastcgi_param[[:space:]]*HTTP_HOST[[:space:]]*\).*/\1$PUBLIC_HOST;/" \
        -e "s/^\(fastcgi_param[[:space:]]*SERVER_PORT[[:space:]]*\).*/\1$HTTPS_PORT;/" \
        /etc/nginx/fastcgi_params \
        > /etc/nginx/inception_fastcgi_params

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
