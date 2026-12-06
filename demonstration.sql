-- 1. Нарушение CHECK (оценка должна быть от 1 до 5)
DO $$ BEGIN
    INSERT INTO Review (user_id, course_id, rating) VALUES (1, 1, 10);
EXCEPTION WHEN others THEN
    RAISE NOTICE 'Ошибка: Оценка должна быть от 1 до 5. Текст ошибки: %', SQLERRM;
END; $$;

-- 2. Нарушение FOREIGN KEY (несуществующий пользователь)
DO $$ BEGIN
    INSERT INTO Enrollment (user_id, course_id) VALUES (9999, 1);
EXCEPTION WHEN others THEN
    RAISE NOTICE 'Ошибка: Студент с таким ID не найден. Текст ошибки: %', SQLERRM;
END; $$;

-- 3. Нарушение UNIQUE (повторная запись на курс)
-- (Внимание: перед запуском убедитесь, что в Enrollment есть запись user_id=1, course_id=1)
DO $$ BEGIN
    INSERT INTO Enrollment (user_id, course_id) VALUES (1, 1); 
EXCEPTION WHEN others THEN
    RAISE NOTICE 'Ошибка: Студент уже записан на этот курс. Текст ошибки: %', SQLERRM;
END; $$;

-- 4. Нарушение NOT NULL (пустое имя пользователя)
DO $$ BEGIN
    INSERT INTO "User" (email, full_name, role) VALUES ('test@test.ru', NULL, 'student');
EXCEPTION WHEN others THEN
    RAISE NOTICE 'Ошибка: Имя пользователя не может быть пустым. Текст ошибки: %', SQLERRM;
END; $$;

-- 5. Нарушение PRIMARY KEY (дубликат ID курса)
DO $$ BEGIN
    INSERT INTO Course (course_id, title, price, teacher_id) VALUES (1, 'Курс', 100, 1);
EXCEPTION WHEN others THEN
    RAISE NOTICE 'Ошибка: Курс с таким ID уже существует. Текст ошибки: %', SQLERRM;
END; $$;