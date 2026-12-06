-- Добавление таблицы Платежей (для отслеживания выручки)
CREATE TABLE Payment (
    payment_id SERIAL PRIMARY KEY,
    enrollment_id INTEGER NOT NULL REFERENCES Enrollment(enrollment_id) ON DELETE CASCADE,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    payment_date TIMESTAMP NOT NULL DEFAULT NOW(),
    status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'completed', 'failed'))
);
CREATE INDEX idx_payment_enrollment ON Payment(enrollment_id);

-- Добавление таблицы Сертификатов (выдается после завершения)
CREATE TABLE Certificate (
    certificate_id SERIAL PRIMARY KEY,
    enrollment_id INTEGER NOT NULL UNIQUE REFERENCES Enrollment(enrollment_id) ON DELETE CASCADE,
    issue_date TIMESTAMP NOT NULL DEFAULT NOW(),
    certificate_url VARCHAR(255)
);
CREATE INDEX idx_certificate_enrollment ON Certificate(enrollment_id);