# ДЗ № 8. Программный доступ к PostgreSQL из Python

Мокрецов Дмитрий Евгеньевич, ДЭ 18-25.

В ноутбуке сохранены код, результаты и проверки восьми упражнений семинара. [Открыть решение](seminar8.ipynb) · [Условия преподавателя](https://github.com/Applsin/databases_2026/blob/main/СУБД_5/семинары/студентам/семинар_8/окружение/seminar8.ipynb)

## Результаты

| № | Что проверялось | Результат сохранённого запуска |
|---|---|---|
| 1 | Поиск товара по точному названию | Для `apple` найдена строка `(1, 'apple', 10)`. Сорт с апострофом тоже найден, неизвестное название дало пустой список. |
| 2 | Откат транзакции при повторном ключе | PostgreSQL вернул код ошибки `23505`. После отката в таблице 0 строк. |
| 3 | Поиск пилота по коду через параметр `%s` | Код `D'ARC` нашёл одного пилота, а `D'ARCO` дал пустой список. |
| 4 | Цикл `execute` и пакетный `executemany` | На 10 000 строк медианы составили 7687,59 и 339,03 мс. Ускорение в 22,68 раза. Первый из проверенных размеров, где пакет победил во всех трёх повторах и продолжал побеждать дальше, составил 10 строк. |
| 5 | Пакетная запись через SQLAlchemy Core | Одним вызовом вставлены 200 измерений. У 99 из них значение выше 50. |
| 6 | Подсчёт количества и среднего по датчикам | Обработаны четыре порции по 50 строк. Для всех пяти датчиков результат совпал с SQL-запросом `GROUP BY`. |
| 7 | Связь между авторами и книгами | После удаления автора осталось 2 связи из 4. Все 3 книги сохранились, у общей книги остался второй автор. |
| 8 | Загрузка пилотов с самолётами | Для одного и того же списка обычная загрузка выполнила 6 запросов, `selectinload` — 2, `joinedload` с `.unique()` — 1. |

Замеры выполнены на Windows с PostgreSQL 16.15 в Docker и Python 3.12.14. Ускорение и порог зависят от задержки соединения и нагрузки.

## Как повторить в Windows

Понадобятся Docker и `uv`. Откройте PowerShell в папке с ноутбуком. Эти команды поднимут отдельную PostgreSQL с временным паролем и назначат свободный локальный порт.

```powershell
$env:PGPASSWORD = [guid]::NewGuid().ToString('N')
$env:POSTGRES_PASSWORD = $env:PGPASSWORD
docker run --rm --detach --name hw08-pg --publish 127.0.0.1::5432 --env POSTGRES_PASSWORD --env POSTGRES_DB=demo postgres:16
$env:PGHOST = '127.0.0.1'
$env:PGPORT = ((docker port hw08-pg 5432/tcp).Trim() -split ':')[-1]
$env:PGDATABASE = 'demo'
$env:PGUSER = 'postgres'
```

В том же окне установите зависимости. Перед запуском ноутбука проверьте готовность базы командой `docker exec hw08-pg pg_isready -h 127.0.0.1 -U postgres -d demo`. Готовая база отвечает `accepting connections`.

```powershell
uv venv --python 3.12 .venv
uv pip install --python .\.venv\Scripts\python.exe "psycopg[binary]==3.3.10" "SQLAlchemy==2.0.59" "pandas==2.3.3" "jupyterlab==4.6.7" "ipykernel==7.4.0" "nbconvert==7.17.2"
.\.venv\Scripts\python.exe -m jupyterlab seminar8.ipynb
```

В JupyterLab выберите **Run → Run All Cells**. Каждый запуск создаёт новую схему и удаляет её в последней ячейке. После работы контейнер можно остановить командой `docker stop hw08-pg`.

Тот же ноутбук можно выполнить целиком из PowerShell. Результат запишется в отдельный файл.

```powershell
.\.venv\Scripts\python.exe -m nbconvert --to notebook --execute --ExecutePreprocessor.timeout=300 --output seminar8-check.ipynb seminar8.ipynb
```
