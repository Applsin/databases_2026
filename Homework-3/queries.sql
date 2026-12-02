-- ДЗ №3. Примеры к ответам Q1–Q6. Запуск через psql в базе demo.
\set ON_ERROR_STOP on
\pset pager off
SET search_path TO bookings, public;
SET bookings.lang TO 'en';
ANALYZE flights, tickets, ticket_flights, boarding_passes, airports_data;

\qecho === Q1. DISTINCT и GROUP BY ===
EXPLAIN (ANALYZE, BUFFERS)
SELECT DISTINCT flight_no FROM flights ORDER BY flight_no;
EXPLAIN (ANALYZE, BUFFERS)
SELECT flight_no FROM flights GROUP BY flight_no ORDER BY flight_no;

-- COLLATE "C" задаёт воспроизводимый порядок для примера с регистром.
SELECT code
FROM (VALUES ('pg0001'), ('PG0001')) AS sample(code)
ORDER BY code COLLATE "C";

\qecho === Q2. Выручка, билеты и уникальные пассажиры ===
-- LIMIT ограничивает диагностический вывод. Сначала показаны рейсы без билетов.
SELECT f.flight_id, f.departure_airport,
       COALESCE(SUM(tf.amount), 0) AS revenue,
       COUNT(tf.ticket_no) AS tickets_count,
       COUNT(DISTINCT t.passenger_id) AS passengers_count
FROM flights f
LEFT JOIN ticket_flights tf ON tf.flight_id = f.flight_id
LEFT JOIN tickets t ON t.ticket_no = tf.ticket_no
GROUP BY f.flight_id, f.departure_airport
ORDER BY tickets_count, f.flight_id
LIMIT 10;

-- Модель Q2. Один пассажир оплатил два разных билета на один рейс.
SELECT SUM(amount) AS revenue, COUNT(*) AS tickets_count,
       COUNT(DISTINCT passenger_id) AS passengers_count
FROM (VALUES ('P1', 3500), ('P1', 4200)) AS example(passenger_id, amount);

\qecho === Q3. Города без вылетов со статусом Cancelled ===
SELECT DISTINCT a.city
FROM airports a
WHERE NOT EXISTS (
    SELECT 1
    FROM airports dep
    JOIN flights f ON f.departure_airport = dep.airport_code
    WHERE dep.city = a.city AND f.status = 'Cancelled'
)
ORDER BY a.city;

-- Модель Q3. NULL сравнивается с кодом, а не с названием города.
SELECT 'SVO' NOT IN (SELECT code FROM (VALUES ('DME'), (NULL)) AS s(code)) AS not_in_result,
       NOT EXISTS (
           SELECT 1 FROM (VALUES ('DME'), (NULL)) AS s(code) WHERE s.code = 'SVO'
       ) AS not_exists_result;

\qecho === Q4. Уникальные пассажиры с посадочным талоном ===
-- Берём один существующий рейс, чтобы увидеть результат без тысяч строк.
SELECT DISTINCT t.passenger_id
FROM boarding_passes bp
JOIN tickets t ON t.ticket_no = bp.ticket_no
WHERE bp.flight_id = (SELECT MIN(flight_id) FROM boarding_passes)
ORDER BY t.passenger_id
LIMIT 10;

-- Сверка: существует ли талон без соответствующей пары в ticket_flights.
SELECT COUNT(*) AS boarding_passes_without_ticket_flight
FROM boarding_passes bp
LEFT JOIN ticket_flights tf ON tf.ticket_no = bp.ticket_no AND tf.flight_id = bp.flight_id
WHERE tf.ticket_no IS NULL;

\qecho === Q5. DEFAULT для существующих и новых строк ===
BEGIN;
CREATE TEMP TABLE flights_defaults_demo (id integer PRIMARY KEY);
INSERT INTO flights_defaults_demo (id) VALUES (1);
ALTER TABLE flights_defaults_demo ADD COLUMN is_delayed boolean DEFAULT false;
SELECT attmissingval::text AS old_rows_default
FROM pg_attribute
WHERE attrelid = 'flights_defaults_demo'::regclass AND attname = 'is_delayed';
ALTER TABLE flights_defaults_demo ALTER COLUMN is_delayed SET DEFAULT true;
INSERT INTO flights_defaults_demo (id) VALUES (2);
SELECT id, is_delayed FROM flights_defaults_demo ORDER BY id;
ROLLBACK;

\qecho === Q6. AVG и COUNT ===
SELECT AVG(actual_departure - scheduled_departure) AS avg_delay,
       COUNT(actual_departure) AS measured_departures,
       COUNT(aircraft_code) AS count_aircraft_code,
       COUNT(*) AS count_all_flights
FROM flights;
