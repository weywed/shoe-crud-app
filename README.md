# Магазин обуви

Каталог на Node.js, Express и PostgreSQL. В нём можно искать обувь, выбирать поставщика и сортировать товары по количеству на складе. Администратор также может добавлять, редактировать и удалять товары.

## Как запустить

Проект проверялся на Node.js 24 и PostgreSQL 17.12. Команды выполняются из папки проекта.

```bash
npm ci
```

При первом запуске создайте базу и загрузите данные. Вместо `postgres` укажите своего пользователя PostgreSQL.

```bash
createdb -h localhost -U postgres shoe_store
psql -h localhost -U postgres -d shoe_store -v ON_ERROR_STOP=1 -f database/shoe_store.sql
```

В дампе уже есть таблицы и данные. Если база заполнена, этот шаг можно пропустить.

Создайте файл `.env` рядом с `server.js`.

```env
DB_USER=postgres
DB_HOST=localhost
DB_PORT=5432
DB_DATABASE=shoe_store
PORT=5000
SESSION_SECRET=
```

В `DB_USER` укажите того же пользователя. Если для подключения нужен пароль, добавьте в файл `PGPASSWORD=свой_пароль`.

Скопируйте результат этой команды в `.env` после `SESSION_SECRET=`.

```bash
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

Запустите сервер.

```bash
node server.js
```

Откройте [http://127.0.0.1:5000](http://127.0.0.1:5000). Посмотреть все 30 товаров можно в гостевом режиме. Логины и пароли для остальных ролей есть в [user_import.xlsx](https://github.com/sseezov/demo_2026_DOCS/blob/main/%D0%9F%D1%80%D0%B8%D0%BB_%D0%BE%D0%B1%D1%80%D0%B0%D0%B7%D0%B5%D1%86_%D0%9A%D0%9E%D0%94_09.02.07-2-2026/%D0%91%D0%A3/%D0%9C%D0%BE%D0%B4%D1%83%D0%BB%D1%8C%201/%D0%9F%D1%80%D0%B8%D0%BB_2_%D0%9E%D0%97_%D0%9A%D0%9E%D0%94%2009.02.07-2-2026-%D0%9C1/import/user_import.xlsx) из материалов задания.

## Документация

- [ER-диаграмма](docs/erd.pdf)
- [Блок-схема](docs/algorithm.pdf)
- [Отчёт со скриншотами](docs/report.docx)

При импорте в заказе № 7 дата 30.02.2025 заменена на 28.02.2025.
