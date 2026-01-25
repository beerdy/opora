# VPS Beauty — Технические требования (Rails + Postgres + ActiveAdmin + Docker)

## 1) Стек
- **Ruby on Rails** (современная версия Rails 7/8 допустима)
- **PostgreSQL**
- **ActiveAdmin** для админ-панели
- **ActiveStorage** для изображений и файлов
- **ActionText (Trix)** для rich‑редактора текстов
- **Адаптивная mobile-first верстка** (рекомендуется Tailwind через rails css)

---

## 2) Обязательная структура репозитория
- `docker-compose.yml` лежит в **корне** проекта.
- код Rails проекта лежит в `./src/vps_beauty`

Пример:
```
./docker-compose.yml
./src/vps_beauty/
  Dockerfile
  entrypoint.sh
  Gemfile
  ...
```

---

## 3) Docker Compose (обязательно)
Docker Compose должен поднимать минимум 2 сервиса:
- `db` — Postgres с volume
- `web` — Rails app

Требования:
- проброс порта Rails `3000:3000`
- volume для исходников `./src/vps_beauty:/app`
- volume для `storage` (ActiveStorage)
- `DATABASE_URL` указывает на контейнер `db`
- команда запуска включает `db:prepare` (или миграции) и старт сервера

---

## 4) Dockerfile для Rails
Требования:
- базовый образ `ruby:3.x-slim`
- установка `libpq-dev`, `build-essential` и др. зависимостей для сборки гемов
- `bundle install`
- `entrypoint.sh` удаляет `tmp/pids/server.pid` перед стартом

---

## 5) Гемы и админка
Обязательные гемы:
- `activeadmin`
- `devise`

Рекомендуемые (по удобству):
- `activeadmin_addons` (UI-улучшения)

В админке должно быть удобно:
- загружать изображения (ActiveStorage)
- редактировать тексты rich (ActionText)
- править контакты/реквизиты в одной форме

---

## 6) Модели данных (минимальный набор)
### 6.1 Page — страницы контента
Поля (минимум):
- `slug` (уникальный): `training`, `equipment`
- `title`
- `published` (bool)
Дополнительно:
- `meta_title`, `meta_description`

Связи:
- `has_rich_text :body`
- `has_one_attached :hero_image`

### 6.2 Product — товары каталога
Поля:
- `name`
- `model`
- `price_cents` (опционально)
- `short_description`
- `published` (bool)
- `sort_order` (опционально)

Связи:
- `has_rich_text :description`
- `has_many_attached :images`

### 6.3 Setting — контакты/реквизиты (одна запись)
Поля (минимум):
- `phone`, `whatsapp`, `telegram`, `vk`, `email`
- `city`, `address`
- `inn`, `ogrn`

Рекомендация: метод `Setting.instance`, возвращающий единственную запись.

---

## 7) Роутинг (2 страницы)
- `root` → `/training`
- `/training` → обучение (Page slug: training)
- `/equipment` → продажа + каталог (Page slug: equipment + Product list)
- `/admin` → ActiveAdmin

---

## 8) Контроллеры и отображение
### PagesController#training
- загружает Page(slug=training, published=true)
- загружает Setting.instance

### ProductsController#index
- загружает Page(slug=equipment, published=true)
- загружает Setting.instance
- загружает опубликованные Product (с сортировкой)

---

## 9) ActiveAdmin ресурсы
Должны быть настроены:
- **Page**: редактирование `slug/title/published`, загрузка `hero_image`, поле `body` как `action_text`
- **Product**: изображения (multiple), `description` как `action_text`, сортировка и публикация
- **Setting**: редактирование единственной записи (без создания/удаления) — «Контакты и реквизиты»

---

## 10) Seeds (начальные данные)
В `db/seeds.rb`:
- создать/обновить `Setting.instance` (город/контакты/реквизиты — заглушки допустимы)
- создать две страницы `training` и `equipment` (published=true)
- создать 6 товаров каталога:
  - Keylaser K808C
  - Keylaser K808PRO
  - Keylaser K800
  - Keylaser K17
  - Keylaser K22
  - Keylaser K18

---

## 11) Адаптивность и фронтенд
Требования:
- mobile-first, корректная работа на ширинах 360–430px
- крупные CTA кнопки на мобиле
- карточки товаров перестраиваются 1 → 2 → 3 колонки (sm/lg)
- базовые улучшения доступности: контраст, размеры шрифта, фокус‑стили

---

## 12) Переменные окружения
Минимально:
- `DATABASE_URL`
- `RAILS_ENV`
- `SECRET_KEY_BASE` (в проде обязательно реальный)

---

## 13) Команды запуска
Из корня репо:
```bash
docker compose up --build
```

Должно поднимать приложение на:
- `http://localhost:3000`
- админку `http://localhost:3000/admin`

---

## 14) Критерии приёмки (технические)
- `docker compose up --build` поднимает web+db без ручных действий.
- Миграции выполняются автоматически (`db:prepare`/`db:migrate`).
- Изображения через ActiveStorage сохраняются в volume и не теряются при перезапуске.
- Контент и каталог полностью управляются через ActiveAdmin.
- `/training` и `/equipment` доступны и корректно отображаются на мобиле.
