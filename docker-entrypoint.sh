#!/bin/bash
set -e

# подхватить secret из файла, если переменная не задана
if [ -z "${SECRET_KEY_BASE:-}" ] && [ -f /app/.secret_key_base ]; then
  export SECRET_KEY_BASE="$(tr -d '\r\n' < /app/.secret_key_base)"
fi

# Удаляем server.pid, если он остался от предыдущего запуска,
# чтобы избежать ошибок при перезапуске контейнера.
if [ -f /app/tmp/pids/server.pid ]; then
  rm /app/tmp/pids/server.pid
fi

echo "Entrypoint: Ожидание запуска PostgreSQL..."
# Используем утилиту pg_isready для проверки доступности базы данных.
# Переменные окружения (например, POSTGRES_USER) берутся из env_file.
until pg_isready -h postgres -p 5432 -U "${POSTGRES_USER:-appuser}"; do
  >&2 echo "Entrypoint: Postgres недоступен - ожидание..."
  sleep 1
done
>&2 echo "Entrypoint: Postgres доступен. Подготовка базы данных..."

# Подготовка БД: создание, загрузка схемы, миграции и сиды (если необходимо).
# Команда `db:prepare` идемпотентна и безопасна для повторного запуска.
bundle exec rails db:prepare

# Выполнение основной команды контейнера (переданной через `command` в docker-compose.yml)
exec "$@"