-- 1 Автоматическое начисление баллов за подтверждённые достижения
CREATE FUNCTION portfolio.set_points()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.status = 'confirmed' THEN
        NEW.points_awarded := portfolio.calc_points(NEW.kind_id, NEW.place);
    ELSE
        NEW.points_awarded := 0;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trigger_achievement_set_points
BEFORE INSERT OR UPDATE
ON portfolio.achievement
FOR EACH ROW
EXECUTE FUNCTION portfolio.set_points();


-- пример до (статус pending, баллы 0)
SELECT achievement_id, status, place, points_awarded
FROM portfolio.achievement WHERE achievement_id = 1;

CALL portfolio.review_achievement(1, 'confirmed');

-- после (статус confirmed, баллы начислены сами)
SELECT achievement_id, status, place, points_awarded
FROM portfolio.achievement WHERE achievement_id = 1;

-- и новая запись в журнале
SELECT * FROM portfolio.change_log WHERE achievement_id = 1 ORDER BY log_id;


-- 2 Нельзя указать дату достижения раньше даты самого мероприятия
CREATE FUNCTION portfolio.check_achievement_date()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_event_date DATE;
BEGIN
    SELECT event_date
    INTO v_event_date
    FROM portfolio.event
    WHERE event_id = NEW.event_id;

    IF NEW.achieved_date < v_event_date THEN
        RAISE EXCEPTION 'Дата достижения раньше даты мероприятия (%)', v_event_date;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trigger_achievement_check_date
BEFORE INSERT OR UPDATE
ON portfolio.achievement
FOR EACH ROW
EXECUTE FUNCTION portfolio.check_achievement_date();


-- пример  ошибка (дата достижения раньше даты мероприятия)
UPDATE portfolio.achievement
SET achieved_date = '2000-11-24'
WHERE achievement_id = 3;
