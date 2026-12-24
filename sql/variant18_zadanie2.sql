-- Вариант 18: Спортзал с абонементами
-- Задание 2: Основная схема (13 таблиц, PostgreSQL 15+)

CREATE SCHEMA IF NOT EXISTS gym_core_v18;
SET search_path TO gym_core_v18;

-- 1. Клиенты
CREATE TABLE clients (
    client_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(150),
    health_notes TEXT, -- скрывается от администратора
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Типы абонементов
CREATE TABLE membership_types (
    type_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    duration_days INT NOT NULL CHECK (duration_days > 0),
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);

-- 3. Скидки
CREATE TABLE discounts (
    discount_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    percent NUMERIC(5,2) NOT NULL CHECK (percent > 0 AND percent <= 100),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 4. Купленные абонементы клиентов
CREATE TABLE memberships (
    membership_id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES clients(client_id),
    type_id SMALLINT NOT NULL REFERENCES membership_types(type_id),
    discount_id SMALLINT REFERENCES discounts(discount_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'frozen', 'expired', 'cancelled')),
    CONSTRAINT chk_membership_dates CHECK (end_date >= start_date)
);

-- 5. Заморозки абонементов
CREATE TABLE freezes (
    freeze_id BIGSERIAL PRIMARY KEY,
    membership_id BIGINT NOT NULL REFERENCES memberships(membership_id),
    freeze_start DATE NOT NULL,
    freeze_end DATE NOT NULL,
    reason VARCHAR(200),
    CONSTRAINT chk_freeze_dates CHECK (freeze_end >= freeze_start)
);

-- 6. Сотрудники (администраторы)
CREATE TABLE employees (
    employee_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    role_name VARCHAR(50) NOT NULL CHECK (role_name IN ('admin', 'senior_admin', 'manager')),
    phone VARCHAR(30) NOT NULL UNIQUE
);

-- 7. Тренеры
CREATE TABLE trainers (
    trainer_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE
);

-- 8. Залы
CREATE TABLE halls (
    hall_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    capacity INT NOT NULL CHECK (capacity > 0)
);

-- 9. Инвентарь
CREATE TABLE equipment (
    equipment_id BIGSERIAL PRIMARY KEY,
    hall_id SMALLINT NOT NULL REFERENCES halls(hall_id),
    name VARCHAR(120) NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    condition VARCHAR(30) NOT NULL DEFAULT 'good'
);

-- 10. Услуги
CREATE TABLE services (
    service_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);

-- 11. Групповые занятия и расписание
CREATE TABLE group_classes (
    class_id BIGSERIAL PRIMARY KEY,
    service_id SMALLINT NOT NULL REFERENCES services(service_id),
    hall_id SMALLINT NOT NULL REFERENCES halls(hall_id),
    trainer_id BIGINT NOT NULL REFERENCES trainers(trainer_id),
    title VARCHAR(150) NOT NULL,
    starts_at TIMESTAMP NOT NULL,
    duration_min INT NOT NULL CHECK (duration_min > 0)
);

-- 12. Посещения
CREATE TABLE visits (
    visit_id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES clients(client_id),
    membership_id BIGINT NOT NULL REFERENCES memberships(membership_id),
    hall_id SMALLINT REFERENCES halls(hall_id),
    class_id BIGINT REFERENCES group_classes(class_id),
    visited_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 13. Оплаты
CREATE TABLE payments (
    payment_id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES clients(client_id),
    membership_id BIGINT REFERENCES memberships(membership_id),
    service_id SMALLINT REFERENCES services(service_id),
    employee_id BIGINT REFERENCES employees(employee_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    method VARCHAR(20) NOT NULL CHECK (method IN ('card', 'sbp', 'cash')),
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_memberships_client_dates ON memberships(client_id, start_date, end_date);
CREATE INDEX idx_visits_client_time ON visits(client_id, visited_at);
CREATE INDEX idx_payments_client_time ON payments(client_id, paid_at);
CREATE INDEX idx_group_classes_starts_at ON group_classes(starts_at);
