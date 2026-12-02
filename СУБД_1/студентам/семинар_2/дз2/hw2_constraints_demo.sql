SET search_path TO food_delivery;

-- 1. Нарушение CHECK (отрицательная цена блюда)
BEGIN
    INSERT INTO dishes (restaurant_id, name, price)
    VALUES (1, 'Тестовая пицца', -100);
EXCEPTION
    WHEN others THEN
        RAISE NOTICE 'Ошибка: цена блюда не может быть отрицательной. Текст ошибки: %', SQLERRM;
END;
;

-- 2. Нарушение FOREIGN KEY (несуществующий ресторан)
DO $$
BEGIN
    INSERT INTO orders (user_id, restaurant_id, courier_id, status, total_amount)
    VALUES (1, 999, 1, 'created', 500);
EXCEPTION
    WHEN others THEN
        RAISE NOTICE 'Ошибка: нельзя создать заказ для несуществующего ресторана. Текст ошибки: %', SQLERRM;
END;
$$;

-- 3. Нарушение UNIQUE (такой email уже есть)
DO $$
BEGIN
    INSERT INTO users (email, full_name)
    VALUES ('anna@mail.ru', 'Анна Вторая');
EXCEPTION
    WHEN others THEN
        RAISE NOTICE 'Ошибка: пользователь с таким email уже зарегистрирован. Текст ошибки: %', SQLERRM;
END;
$$;

-- 4. Нарушение NOT NULL (не указан адрес ресторана)
DO $$
BEGIN
    INSERT INTO restaurants (name, address, rating)
    VALUES ('Новое кафе', NULL, 4.5);
EXCEPTION
    WHEN others THEN
        RAISE NOTICE 'Ошибка: нельзя добавить ресторан без адреса. Текст ошибки: %', SQLERRM;
END;
$$;

-- 5. Нарушение сложного CHECK (доставленный заказ без курьера)
DO $$
BEGIN
    INSERT INTO orders (user_id, restaurant_id, courier_id, status, total_amount)
    VALUES (1, 1, NULL, 'delivered', 700);
EXCEPTION
    WHEN others THEN
        RAISE NOTICE 'Ошибка: у доставленного заказа обязательно должен быть курьер. Текст ошибки: %', SQLERRM;
END;
$$;