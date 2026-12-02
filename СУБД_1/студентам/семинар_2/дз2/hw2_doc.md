# Домашнее задание №2 (Food Delivery)

## Часть 1. Дополнение схемы

К схеме из ДЗ №1 (`food_delivery`) добавлены две новые таблицы:

1. `categories` (`category_id`, `name`) — категории блюд (например: Пицца, Суши, Острое).

2. `dish_categories` (`dish_id`, `category_id`) — связующая таблица для связи M:N между блюдами и категориями.

### Реализация M:N

У одного блюда может быть несколько категорий, а в одной категории много блюд — это связь многие-ко-многим (M:N). Как на семинарах, она сделана через отдельную связующую таблицу `dish_categories` с составным ключом `PRIMARY KEY (dish_id, category_id)` и внешними ключами `ON DELETE CASCADE`.

**Что будет при `DROP TABLE ... CASCADE`:**

* Если выполнить `DROP TABLE categories CASCADE;`, то удалится сама таблица `categories` и автоматически удалится внешний ключ в `dish_categories`. Сама таблица `dish_categories` и строки в ней останутся, но связь нарушится.

* А при обычном удалении строки (`DELETE FROM categories WHERE ...`) из-за `ON DELETE CASCADE` просто удалятся связанные записи в `dish_categories`, а сами блюда останутся на месте.

### Индексы под частые запросы из ДЗ №1

* Работающие рестораны с рейтингом > 4.5 → `idx_restaurants_active_rating (is_active, rating)`

* Доступные блюда ресторана → `idx_dishes_restaurant_available (restaurant_id, is_available)`

* История заказов пользователя → `idx_orders_user_date (user_id, created_at)`

* Состав заказа → `idx_order_items_order_id (order_id)` и `idx_order_items_dish_id (dish_id)`

* Свободные курьеры с рейтингом >= 4.8 → `idx_couriers_available_rating (is_available, rating)`

* Поиск блюд по категории → `idx_dish_categories_category_id (category_id)`

## Часть 3. Таблица нарушений ограничений

| № | Ограничение | Выполняемый запрос (SQL) | Сообщение СУБД | Понятное сообщение для пользователя | Как исправить | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| 1 | CHECK | `INSERT INTO dishes (restaurant_id, name, price) VALUES (1, 'Тестовая пицца', -100)` | `new row for relation "dishes" violates check constraint "dishes_price_check"` | Цена блюда не может быть отрицательной | Указать цену >= 0 | 
| 2 | FOREIGN KEY | `INSERT INTO orders (user_id, restaurant_id, courier_id, status, total_amount) VALUES (1, 999, 1, 'created', 500)` | `insert or update on table "orders" violates foreign key constraint "orders_restaurant_id_fkey"` | Нельзя создать заказ для несуществующего ресторана | Указать существующий `restaurant_id` (например, 1) | 
| 3 | UNIQUE | `INSERT INTO users (email, full_name) VALUES ('anna@mail.ru', 'Анна Вторая')` | `duplicate key value violates unique constraint "users_email_key"` | Пользователь с таким email уже зарегистрирован | Ввести другой email | 
| 4 | NOT NULL | `INSERT INTO restaurants (name, address, rating) VALUES ('Новое кафе', NULL, 4.5)` | `null value in column "address" of relation "restaurants" violates not-null constraint` | Нельзя добавить ресторан без адреса | Указать адрес ресторана | 
| 5 | Сложный CHECK | `INSERT INTO orders (user_id, restaurant_id, courier_id, status, total_amount) VALUES (1, 1, NULL, 'delivered', 700)` | `new row for relation "orders" violates check constraint "orders_check"` | У доставленного заказа обязательно должен быть курьер | Назначить курьера (`courier_id`) или выбрать другой статус | 

## Выводы

Ограничения целостности в PostgreSQL не дают записать в базу некорректные данные (отрицательные цены, дубликаты email, заказы без ресторана или курьера). Связь M:N через таблицу `dish_categories` позволяет удобно привязывать категории к блюдам без дублирования, а добавленные индексы ускоряют основные запросы из ДЗ №1.