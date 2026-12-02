-- Пересоздаём схему, чтобы скрипт можно было запускать повторно
DROP SCHEMA IF EXISTS food_delivery CASCADE;
CREATE SCHEMA food_delivery;
SET search_path TO food_delivery;

-- 1. Пользователи
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT NOW()
);

-- 2. Курьеры
CREATE TABLE couriers (
    courier_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    rating DECIMAL(2, 1) CHECK (rating >= 1 AND rating <= 5),
    is_available BOOLEAN DEFAULT TRUE
);

-- 3. Рестораны
CREATE TABLE restaurants (
    restaurant_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    rating DECIMAL(2, 1) CHECK (rating >= 0 AND rating <= 5),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 4. Блюда
CREATE TABLE dishes (
    dish_id SERIAL PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    is_available BOOLEAN DEFAULT TRUE
);

-- 5. Заказы
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id) ON DELETE RESTRICT,
    courier_id INTEGER REFERENCES couriers(courier_id) ON DELETE SET NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'created'
        CHECK (status IN ('created', 'preparing', 'in_delivery', 'delivered', 'cancelled')),
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0),
    created_at TIMESTAMP DEFAULT NOW(),
    delivered_at TIMESTAMP,
    CHECK (status != 'delivered' OR courier_id IS NOT NULL)
);

-- 6. Позиции заказа
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    dish_id INTEGER NOT NULL REFERENCES dishes(dish_id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price_at_moment DECIMAL(10, 2) NOT NULL CHECK (price_at_moment >= 0),
    UNIQUE (order_id, dish_id)
);

-- 7. Отзывы
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    order_id INTEGER UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Новые таблицы (ДЗ №2)

-- 8. Категории блюд
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

-- 9. Связующая таблица M:N (блюда и категории)
CREATE TABLE dish_categories (
    dish_id INTEGER NOT NULL REFERENCES dishes(dish_id) ON DELETE CASCADE,
    category_id INTEGER NOT NULL REFERENCES categories(category_id) ON DELETE CASCADE,
    PRIMARY KEY (dish_id, category_id)
);

-- Индексы на внешние ключи и частые запросы из ДЗ №1
CREATE INDEX idx_restaurants_active_rating ON restaurants(is_active, rating);
CREATE INDEX idx_dishes_restaurant_available ON dishes(restaurant_id, is_available);
CREATE INDEX idx_orders_user_date ON orders(user_id, created_at);
CREATE INDEX idx_orders_restaurant_id ON orders(restaurant_id);
CREATE INDEX idx_orders_courier_id ON orders(courier_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_dish_id ON order_items(dish_id);
CREATE INDEX idx_couriers_available_rating ON couriers(is_available, rating);
CREATE INDEX idx_reviews_user_id ON reviews(user_id);
CREATE INDEX idx_reviews_restaurant_id ON reviews(restaurant_id);
CREATE INDEX idx_dish_categories_category_id ON dish_categories(category_id);

-- Тестовые данные
INSERT INTO users (email, full_name, phone) VALUES
('anna@mail.ru', 'Анна Смирнова', '+79001112233'),
('ivan@mail.ru', 'Иван Петров', '+79002223344');

INSERT INTO couriers (full_name, phone, rating, is_available) VALUES
('Алексей Волков', '+79015550001', 4.9, TRUE),
('Дмитрий Соколов', '+79015550002', 4.8, TRUE);

INSERT INTO restaurants (name, address, rating, is_active) VALUES
('Пицца Рома', 'ул. Ленина, 10', 4.8, TRUE),
('Токио Суши', 'пр. Мира, 25', 4.6, TRUE);

INSERT INTO dishes (restaurant_id, name, description, price, is_available) VALUES
(1, 'Маргарита', 'Сыр и томаты', 650.00, TRUE),
(1, 'Пепперони', 'Острая пицца', 790.00, TRUE),
(2, 'Филадельфия', 'Ролл с лососем', 580.00, TRUE);

INSERT INTO categories (name) VALUES
('Пицца'),
('Суши'),
('Острое');

INSERT INTO dish_categories (dish_id, category_id) VALUES
(1, 1),
(2, 1),
(2, 3),
(3, 2);

INSERT INTO orders (user_id, restaurant_id, courier_id, status, total_amount) VALUES
(1, 1, 1, 'delivered', 1440.00),
(2, 2, 2, 'in_delivery', 580.00);

INSERT INTO order_items (order_id, dish_id, quantity, price_at_moment) VALUES
(1, 1, 1, 650.00),
(1, 2, 1, 790.00),
(2, 3, 1, 580.00);