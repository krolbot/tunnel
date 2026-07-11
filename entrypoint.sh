#!/bin/sh
set -eu

fail() {
    echo "Error: $*" >&2
    exit 1
}

# Проверка наличия токена
if [ -z "${AUTH_TOKEN:-}" ]; then
    fail "AUTH_TOKEN is not set. Please provide authentication token."
fi

# Установка порта по умолчанию если не указан
PORT=${PORT:-80}
case "$PORT" in
    ''|*[!0-9]*) fail "PORT must be a number between 1 and 65535" ;;
esac
if [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
    fail "PORT must be a number between 1 and 65535"
fi

# Установка удаленного хоста по умолчанию если не указан
REMOTE_HOST=${REMOTE_HOST:-t.letsmake.cc}
case "$REMOTE_HOST" in
    ''|*[!A-Za-z0-9._:-]*) fail "REMOTE_HOST contains unsupported characters" ;;
esac

if [ -n "${SUBDOMAIN:-}" ]; then
    case "$SUBDOMAIN" in
        *[!A-Za-z0-9-]*|''|*-|-* ) fail "SUBDOMAIN must be a DNS label: letters, digits and hyphens only" ;;
    esac
    if [ "${#SUBDOMAIN}" -gt 63 ]; then
        fail "SUBDOMAIN must be 63 characters or less"
    fi
fi

# Настройка и запуск Portr. Все значения передаются отдельными argv, без word splitting.
portr auth set --token "$AUTH_TOKEN" --remote "$REMOTE_HOST"

if [ -n "${SUBDOMAIN:-}" ]; then
    exec portr http "$PORT" --subdomain "$SUBDOMAIN"
else
    exec portr http "$PORT"
fi
