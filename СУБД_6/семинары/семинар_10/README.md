# ДЗ №10. PL/pgSQL, триггеры и представления

Решения в [seminar10-solution.ipynb](./seminar10-solution.ipynb).

## Запуск

Нужны Python, Jupyter и PostgreSQL. Ноутбук подключается к `demo` на `localhost:5432` от пользователя `postgres`.

```bash
docker run -d --name seminar10-db -p 127.0.0.1:5432:5432 \
  -e POSTGRES_DB=demo -e POSTGRES_PASSWORD=postgres postgres:16
python -m pip install "psycopg[binary]" jupyterlab
PGPASSWORD=postgres python -m jupyterlab
```

## Что проверил

Дважды запустил весь ноутбук на PostgreSQL 16.16. Решены шесть упражнений и дз

| Проверка | Результат |
|---|---|
| Деактивация | Статус сменился с `ACTIVE` на `INACTIVE`, заполнился `updated_at` |
| Повторный вызов | Статус и `updated_at` остались прежними |
| Удаление активной записи | Триггер вернул ошибку. После деактивации запись удалилась |
| Изменение имени | Триггер обновил `updated_at` |
| Вызов с отсутствующим `id = -1` | Клиент получил `P0001`. В отдельном соединении видна запись в `error_log` |
| Аудит | ROW сохранил данные строки, STATEMENT добавил запись об операции |

Процедура сохраняет журнал после выхода из блока `EXCEPTION`, делает `COMMIT` и возвращает ошибку с исходным SQLSTATE.