-- 1 Сколько баллов дать (базовые баллы + бонус за место)
CREATE OR REPLACE FUNCTION portfolio.calc_points(p_kind_id INTEGER, p_place INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_points INTEGER;
BEGIN
    SELECT base_points
    INTO v_points
    FROM portfolio.achievement_kind
    WHERE kind_id = p_kind_id;

    IF v_points IS NULL THEN
        RAISE EXCEPTION 'Вид достижения % не найден', p_kind_id;
    END IF;

    IF p_place = 1 THEN
        v_points := v_points + 20;
    ELSIF p_place = 2 THEN
        v_points := v_points + 12;
    ELSIF p_place = 3 THEN
        v_points := v_points + 6;
    END IF;

    RETURN v_points;
END;
$$;


-- пример вызова
SELECT portfolio.calc_points(1, 1);


-- 2 Портфолио одного участника
CREATE OR REPLACE FUNCTION portfolio.get_person_portfolio(p_person_id INTEGER)
RETURNS TABLE (
    achievement_name VARCHAR,
    achieved_date DATE,
    place INTEGER,
    points INTEGER)
LANGUAGE sql
STABLE
AS $$
    SELECT v.achievement_name, v.achieved_date, v.place, v.points_awarded
    FROM portfolio.v_confirmed_achievements v
    WHERE v.person_id = p_person_id
    ORDER BY v.achieved_date, v.achievement_id;
$$;


-- пример вызова
SELECT * FROM portfolio.get_person_portfolio(1);


-- 3 Университет рассматривает заявку (процедура)
CREATE OR REPLACE PROCEDURE portfolio.review_achievement(
    p_achievement_id INTEGER,
    p_new_status VARCHAR)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR;
BEGIN
    SELECT status
    INTO v_status
    FROM portfolio.achievement
    WHERE achievement_id = p_achievement_id;

    IF v_status IS NULL THEN
        RAISE EXCEPTION 'Достижение % не найдено', p_achievement_id;
    END IF;

    IF v_status IN ('confirmed', 'rejected') THEN
        RAISE EXCEPTION 'ДостижТение % уже рассмотрено', p_achievement_id;
    END IF;

    IF p_new_status NOT IN ('confirmed', 'rejected') OR p_new_status IS NULL THEN
        RAISE EXCEPTION 'Неверный статус';
    END IF;

    UPDATE portfolio.achievement
    SET status = p_new_status
    WHERE achievement_id = p_achievement_id;
END;
$$;

-- пример вызова
CALL portfolio.review_achievement(8, 'confirmed');