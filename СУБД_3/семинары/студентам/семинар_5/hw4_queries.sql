-- hw4_queries.sql
-- Домашнее задание №4 (Семинар 4). БД: demo (demo-medium-en-20170815.sql).
-- Запускать по частям в DBeaver / psql, чтобы снять выводы данных и EXPLAIN (ANALYZE, BUFFERS).

-- ============================================================
-- Задачи с семинара (1.1 – 3.3)
-- ============================================================

-- Задача 1.1. Выполненные рейсы из Москвы за август 2017
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no, departure_airport, actual_departure
FROM flights
WHERE status = 'Arrived'
  AND departure_airport IN ('SVO', 'DME', 'VKO')
  AND actual_departure >= '2017-08-01'
  AND actual_departure <  '2017-09-01'
ORDER BY actual_departure;

-- Задача 1.2. Рейсы с опозданием более 2 часов
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no, scheduled_arrival, actual_arrival,
       ROUND(EXTRACT(EPOCH FROM (actual_arrival - scheduled_arrival)) / 60) AS delay_min
FROM flights
WHERE actual_arrival > scheduled_arrival + INTERVAL '2 hours'
ORDER BY delay_min DESC;

-- Задача 1.3. Количество рейсов по номерам PG04xx
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no, COUNT(*) AS flights_cnt
FROM flights
WHERE flight_no LIKE 'PG04%'
GROUP BY flight_no
ORDER BY flight_no;

-- Задача 2.1. Аэропорты вылета с >500 рейсов и среднее опоздание
EXPLAIN (ANALYZE, BUFFERS)
SELECT departure_airport,
       COUNT(*) AS flights_cnt,
       ROUND(AVG(EXTRACT(EPOCH FROM (actual_arrival - scheduled_arrival)) / 60), 1) AS avg_delay_min
FROM flights
WHERE actual_arrival IS NOT NULL
GROUP BY departure_airport
HAVING COUNT(*) > 500
ORDER BY avg_delay_min DESC;

-- Задача 3.1. Топ-10 самых дорогих билетов
EXPLAIN (ANALYZE, BUFFERS)
SELECT t.passenger_name, tf.amount, f.flight_no,
       dep.city AS departure_city, arr.city AS arrival_city
FROM tickets t
JOIN ticket_flights tf ON tf.ticket_no = t.ticket_no
JOIN flights f         ON f.flight_id = tf.flight_id
JOIN airports dep      ON dep.airport_code = f.departure_airport
JOIN airports arr      ON arr.airport_code = f.arrival_airport
ORDER BY tf.amount DESC
LIMIT 10;

-- Задача 3.2. Все аэропорты с количеством вылетающих рейсов (включая 0)
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS flights_cnt
FROM airports a
LEFT JOIN flights f ON f.departure_airport = a.airport_code
GROUP BY a.airport_code, a.airport_name
ORDER BY flights_cnt;

-- Задача 3.3. Топ-5 пассажиров по суммарным тратам
EXPLAIN (ANALYZE, BUFFERS)
SELECT t.passenger_id, t.passenger_name,
       COUNT(*) AS flights_cnt,
       SUM(tf.amount) AS total_spent
FROM tickets t
JOIN ticket_flights tf ON tf.ticket_no = t.ticket_no
GROUP BY t.passenger_id, t.passenger_name
ORDER BY total_spent DESC
LIMIT 5;

-- ============================================================
-- Основные задания ДЗ №4 (1, 2, 3, 7, 8)
-- ============================================================

-- Задание 1. ROLLUP: помесячная выручка за 2017 (> 10 млрд) + общий итог
EXPLAIN (ANALYZE, BUFFERS)
SELECT date_trunc('month', f.scheduled_departure)::date AS month,
       SUM(tf.amount) AS revenue
FROM flights f
JOIN ticket_flights tf ON tf.flight_id = f.flight_id
WHERE f.scheduled_departure >= '2017-01-01'
  AND f.scheduled_departure <  '2018-01-01'
GROUP BY ROLLUP (1)
HAVING SUM(tf.amount) > 10000000000
    OR GROUPING(date_trunc('month', f.scheduled_departure)::date) = 1
ORDER BY month;

-- Задание 2а. LEFT JOIN: прибывшие рейсы по всем аэропортам (условие в ON — правильно)
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS arrived_cnt
FROM airports a
LEFT JOIN flights f
    ON f.arrival_airport = a.airport_code
   AND f.status = 'Arrived'
GROUP BY a.airport_code, a.airport_name
ORDER BY arrived_cnt;

-- Задание 2б. Контрольный запуск (условие в WHERE — превращает LEFT JOIN в INNER JOIN)
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS arrived_cnt
FROM airports a
LEFT JOIN flights f
    ON f.arrival_airport = a.airport_code
WHERE f.status = 'Arrived'
GROUP BY a.airport_code, a.airport_name
ORDER BY arrived_cnt;

-- Задание 3а. Sargability: неоптимизированный вариант (EXTRACT)
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_id, flight_no, scheduled_departure
FROM flights
WHERE status = 'Arrived'
  AND EXTRACT(YEAR FROM scheduled_departure) = 2017
  AND EXTRACT(MONTH FROM scheduled_departure) = 8
  AND EXTRACT(DOW FROM scheduled_departure) IN (0, 6);

-- Задание 3б. Sargability: оптимизированный вариант (диапазоны дат выходных августа 2017)
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_id, flight_no, scheduled_departure
FROM flights
WHERE status = 'Arrived'
  AND (
      (scheduled_departure >= '2017-08-05' AND scheduled_departure < '2017-08-07') OR
      (scheduled_departure >= '2017-08-12' AND scheduled_departure < '2017-08-14') OR
      (scheduled_departure >= '2017-08-19' AND scheduled_departure < '2017-08-21') OR
      (scheduled_departure >= '2017-08-26' AND scheduled_departure < '2017-08-28')
  );

-- Задание 7а. ANTI-JOIN: вариант с NOT IN
EXPLAIN (ANALYZE, BUFFERS)
SELECT f.flight_id, f.flight_no
FROM flights f
WHERE f.flight_id NOT IN (
    SELECT tf.flight_id
    FROM ticket_flights tf
    WHERE tf.fare_conditions = 'Business'
);

-- Задание 7б. ANTI-JOIN: вариант с NOT EXISTS
EXPLAIN (ANALYZE, BUFFERS)
SELECT f.flight_id, f.flight_no
FROM flights f
WHERE NOT EXISTS (
    SELECT 1
    FROM ticket_flights tf
    WHERE tf.flight_id = f.flight_id
      AND tf.fare_conditions = 'Business'
);

-- Задание 8а. Index Only Scan: ДО создания индекса
EXPLAIN (ANALYZE, BUFFERS)
SELECT status, COUNT(*) FROM flights GROUP BY status;

-- Создаём покрывающий индекс и обновляем Visibility Map
CREATE INDEX idx_flights_status ON flights(status);
VACUUM flights;

-- Задание 8б. Index Only Scan: ПОСЛЕ создания индекса
EXPLAIN (ANALYZE, BUFFERS)
SELECT status, COUNT(*) FROM flights GROUP BY status;