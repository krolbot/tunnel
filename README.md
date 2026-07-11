# Portr Tunnel

Docker-образ для создания HTTP-туннелей с помощью [Portr](https://github.com/amalshaji/portr) v0.0.28-beta.

## Что захарднено

- образ запускает `portr` не от `root`, а от отдельного пользователя;
- бинарник Portr скачивается по закреплённой версии и проверяется через SHA-256;
- `PORT`, `REMOTE_HOST` и `SUBDOMAIN` валидируются перед запуском;
- значения переменных передаются в CLI как отдельные аргументы, без shell word splitting;
- сборка не логинится в GHCR на `pull_request`.

## Запуск

```bash
docker run -d \
  --network host \
  -e AUTH_TOKEN=your_token \
  ghcr.io/webzaytsev/tunnel:latest
```

`--network host` нужен только если туннель должен ходить к сервису на хостовой сети. Не запускайте контейнер с Docker socket или лишними capabilities.

## Переменные окружения

| Переменная  | Обязательная | Описание |
|-------------|--------------|----------|
| AUTH_TOKEN  | Да           | Токен авторизации. Контейнер не запустится без токена |
| SUBDOMAIN   | Нет          | DNS-label для поддомена. Разрешены буквы, цифры и дефисы |
| PORT        | Нет          | Локальный порт для проксирования: число 1–65535, по умолчанию 80 |
| REMOTE_HOST | Нет          | Удалённый хост Portr, по умолчанию `t.letsmake.cc` |

## Docker Compose

```yaml
services:
  portr:
    image: ghcr.io/webzaytsev/tunnel:latest
    network_mode: host
    restart: unless-stopped
    environment:
      AUTH_TOKEN: ${AUTH_TOKEN}
      SUBDOMAIN: ${SUBDOMAIN:-myapp}
      PORT: ${PORT:-80}
      REMOTE_HOST: ${REMOTE_HOST:-t.letsmake.cc}
```
