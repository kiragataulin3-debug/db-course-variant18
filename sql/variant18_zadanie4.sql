-- Вариант 18: Спортзал с абонементами
-- Задание 4: Миграция для уведомлений об окончании абонемента

SET search_path TO gym_core_v18;

ALTER TABLE clients
    ADD COLUMN IF NOT EXISTS notify_enabled BOOLEAN NOT NULL DEFAULT TRUE;

CREATE TABLE IF NOT EXISTS membership_notifications (
    notification_id BIGSERIAL PRIMARY KEY,
    membership_id BIGINT NOT NULL REFERENCES memberships(membership_id),
    client_id BIGINT NOT NULL REFERENCES clients(client_id),
    days_before_end INT NOT NULL CHECK (days_before_end >= 0),
    channel VARCHAR(20) NOT NULL CHECK (channel IN ('sms', 'email', 'push')),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'sent', 'failed')),
    scheduled_at TIMESTAMP NOT NULL,
    sent_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_notifications_status_sched
    ON membership_notifications(status, scheduled_at);
