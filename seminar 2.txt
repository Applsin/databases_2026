# Документация нарушений ограничений (ДЗ №2)

| № | Ограничение | Выполняемый запрос (SQL) | Сообщение СУБД | Понятное сообщение для пользователя | Как исправить |
|---|---|---|---|---|---|
| 1 | CHECK | `INSERT INTO Review (rating) VALUES (10)` | `violates check constraint` | «Оценка должна быть от 1 до 5» | Ввести число от 1 до 5 |
| 2 | FOREIGN KEY | `INSERT INTO Enrollment (user_id) VALUES (9999)` | `violates foreign key constraint` | «Студент с таким ID не найден» | Использовать ID существующего студента |
| 3 | UNIQUE | `INSERT INTO Enrollment (user_id, course_id) VALUES (1, 1)` | `duplicate key value violates unique constraint` | «Студент уже записан на этот курс» | Выбрать другой курс |
| 4 | NOT NULL | `INSERT INTO "User" (full_name) VALUES (NULL)` | `null value in column "full_name" violates not-null constraint` | «Имя пользователя не может быть пустым» | Указать имя |
| 5 | PRIMARY KEY | `INSERT INTO Course (course_id) VALUES (1)` | `duplicate key value violates unique constraint "course_pkey"` | «Курс с таким ID уже существует» | Использовать уникальный ID |