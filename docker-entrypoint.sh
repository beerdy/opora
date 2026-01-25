#!/bin/bash
set -e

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