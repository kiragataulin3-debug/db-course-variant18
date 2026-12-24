-- Вариант 18: Спортзал с абонементами
-- Задание 3: Триггер запрета входа, отчёт удержания, скрытие здоровья

SET search_path TO gym_core_v18;

-- 1. Триггер: запретить вход, если абонемент просрочен, не активен или заморожен
CREATE OR REPLACE FUNCTION fn_block_expired_entry()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR(20);
    v_start DATE;
    v_end DATE;
    v_frozen BOOLEAN;
BEGIN
    SELECT status, start_date, end_date
    INTO v_status, v_start, v_end
    FROM memberships
    WHERE membership_id = NEW.membership_id;

    IF v_status IS NULL THEN
        RAISE EXCEPTION 'Абонемент % не найден', NEW.membership_id;
    END IF;

    IF v_status <> 'active' OR NEW.visited_at::DATE < v_start OR NEW.visited_at::DATE > v_end THEN
        RAISE EXCEPTION 'Вход запрещён: абонемент % неактивен или просрочен', NEW.membership_id;
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM freezes
        WHERE membership_id = NEW.membership_id
          AND NEW.visited_at::DATE BETWEEN freeze_start AND freeze_end
    ) INTO v_frozen;

    IF v_frozen THEN
        RAISE EXCEPTION 'Вход запрещён: абонемент % сейчас заморожен', NEW.membership_id;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_visits_check_membership ON visits;

CREATE TRIGGER trg_visits_check_membership
BEFORE INSERT ON visits
FOR EACH ROW
EXECUTE FUNCTION fn_block_expired_entry();

-- 2. Отчёт: удержание клиентов по месяцам
CREATE OR REPLACE VIEW v_monthly_retention AS
SELECT
    DATE_TRUNC('month', v.visited_at)::DATE AS month,
    COUNT(DISTINCT v.client_id) AS active_clients,
    COUNT(v.visit_id) AS total_visits
FROM visits v
GROUP BY DATE_TRUNC('month', v.visited_at)::DATE
ORDER BY month;

-- 3. Представление для администратора: состояние здоровья скрыто
CREATE OR REPLACE VIEW v_admin_clients_view AS
SELECT
    client_id,
    full_name,
    phone,
    email,
    'СКРЫТО'::TEXT AS health_notes_masked,
    created_at
FROM clients;
