# VPS Contractor

Rails-проект строительной компании РФ.

## Стек
- Ruby on Rails 7
- ActiveAdmin
- Bootstrap 5.3
- PostgreSQL
- Docker Compose

## Локальный запуск (из корня репозитория)
```bash
docker compose up --build contractor
```

После запуска:
- сайт: `http://localhost:<dynamic-port>` (см. `docker compose port contractor 3005`)
- админка: `/admin`

## Документация
См. `docs/`.
# opora
