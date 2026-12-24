-- Вариант 18: Спортзал с абонементами
-- Задание 1: Нормализация до 3НФ / BCNF (PostgreSQL 15+)

CREATE SCHEMA IF NOT EXISTS gym_norm_v18;
SET search_path TO gym_norm_v18;

CREATE TABLE clients (
    client_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE membership_types (
    type_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    duration_days INT NOT NULL CHECK (duration_days > 0),
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE services (
    service_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    base_price NUMERIC(10,2) NOT NULL CHECK (base_price >= 0)
);

CREATE TABLE halls (
    hall_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE trainers (
    trainer_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    specialization VARCHAR(100) NOT NULL
);

CREATE TABLE gym_records_3nf (
    record_id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES clients(client_id),
    membership_type_id SMALLINT NOT NULL REFERENCES membership_types(type_id),
    service_id SMALLINT NOT NULL REFERENCES services(service_id),
    hall_id SMALLINT NOT NULL REFERENCES halls(hall_id),
    trainer_id BIGINT REFERENCES trainers(trainer_id),
    visit_date DATE NOT NULL,
    payment_amount NUMERIC(10,2) NOT NULL CHECK (payment_amount >= 0)
);
