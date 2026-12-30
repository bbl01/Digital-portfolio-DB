-- 1 Подтверждённые достижения (сразу видны фио и название)
-- Это удобно, потому что не нужно каждый раз писать JOIN и проверять статус
CREATE VIEW portfolio.v_confirmed_achievements AS
SELECT
    a.achievement_id,
    a.person_id,
    p.full_name,
    k.name AS achievement_name,
    a.achieved_date,
    a.place,
    a.points_awarded
FROM portfolio.achievement a
JOIN portfolio.person p ON a.person_id = p.person_id
JOIN portfolio.achievement_kind k ON a.kind_id = k.kind_id
WHERE a.status = 'confirmed';


-- 2. Рейтинг школьников (сколько подтверждённых достижений и баллов)
CREATE VIEW portfolio.v_person_rating AS
SELECT
    person_id,
    full_name,
    COUNT(*) AS achievements_count,
    SUM(points_awarded) AS total_points
FROM portfolio.v_confirmed_achievements
GROUP BY person_id, full_name;


-- 3 Из каких школ приходят и с какими результатами (материализованное)
-- для хранения готовой статистики по школам, чтобы не выполнять повторные расчёты при каждом обращении
CREATE MATERIALIZED VIEW portfolio.mv_school_rating AS
SELECT
    s.school_id,
    s.name AS school_name,
    s.city,
    COUNT(*) AS achievements_count,
    SUM(a.points_awarded) AS total_points
FROM portfolio.school s
JOIN portfolio.person p ON s.school_id = p.school_id
JOIN portfolio.achievement a ON p.person_id = a.person_id
WHERE a.status = 'confirmed'
GROUP BY s.school_id, s.name, s.city;

REFRESH MATERIALIZED VIEW portfolio.mv_school_rating;