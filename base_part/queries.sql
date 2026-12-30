-- 1 Подтверждённые достижения участников
-- ФИО, вид достижения, дата, место, баллы, название уровень формат мероприятия
SELECT
    p.full_name,
    ak.name AS achievement_kind,
    a.achieved_date,
    a.place,
    a.points_awarded,
    e.name AS event_name,
    e.event_level,
    et.event_format
FROM portfolio.achievement a
INNER JOIN portfolio.person p ON a.person_id = p.person_id
INNER JOIN portfolio.achievement_kind ak ON a.kind_id = ak.kind_id
LEFT OUTER JOIN portfolio.event e ON a.event_id = e.event_id
LEFT OUTER JOIN portfolio.event_type et ON e.event_type_id = et.event_type_id
WHERE a.status = 'confirmed'
ORDER BY a.achieved_date DESC, p.full_name;


-- 2. Школьники, у которых три и более достижений
-- id, ФИО, почта, колво достижений
SELECT
    p.person_id,
    p.full_name,
    p.email,
    COUNT(a.achievement_id) AS achievements_count
FROM portfolio.person p
INNER JOIN portfolio.achievement a
    ON p.person_id = a.person_id
WHERE p.person_type = 'school_student'
GROUP BY p.person_id, p.full_name, p.email
HAVING COUNT(a.achievement_id) >= 3
ORDER BY achievements_count DESC;


-- 3 Школьники, у которых есть не менее двух подтверждённых достижений
-- id, ФИО, название школы, количество подтверждённых достижений
SELECT
    p.person_id,
    p.full_name,
    s.name AS school_name,
    COUNT(*) AS confirmed_achievements_count
FROM portfolio.person p
INNER JOIN portfolio.school s ON p.school_id = s.school_id
INNER JOIN portfolio.achievement a ON p.person_id = a.person_id
WHERE p.person_type = 'school_student'
    AND a.status = 'confirmed'
GROUP BY p.person_id, p.full_name, s.name
HAVING COUNT(*) >= 2
ORDER BY confirmed_achievements_count DESC, p.full_name;


-- 4 Популярность направлений среди школьников
-- id, код, название, институт, колво интересующихся студентов, средний приоритет направления
SELECT
    d.direction_id,
    d.code,
    d.name AS direction_name,
    d.institute,
    COUNT(*) AS interested_students,
    AVG(pdi.priority) AS average_priority
FROM portfolio.person_direction_interest pdi
INNER JOIN portfolio.person p ON pdi.person_id = p.person_id
INNER JOIN portfolio.study_direction d ON pdi.direction_id = d.direction_id
WHERE p.person_type = 'school_student'
GROUP BY d.direction_id, d.code, d.name, d.institute
ORDER BY interested_students DESC, average_priority;


-- 5 Результаты школьников по каждой школе (для подтверженных достижений)
-- id школы, название школы, город, колво подтвержденных достижений, общее колво баллов
SELECT
    s.school_id,
    s.name AS school_name,
    s.city,
    COUNT(*) AS confirmed_achievements_count,
    SUM(a.points_awarded) AS total_points
FROM portfolio.school s
INNER JOIN portfolio.person p ON s.school_id = p.school_id
INNER JOIN portfolio.achievement a ON p.person_id = a.person_id
WHERE p.person_type = 'school_student'
    AND a.status = 'confirmed'
GROUP BY s.school_id, s.name, s.city
ORDER BY total_points DESC, school_name;


-- 6 Статистика по мероприятиям
-- тип, уровень мероприятия, дата, колво связанных достижений, средний балл
SELECT
    e.event_id,
    e.name AS event_name,
    et.name AS event_type,
    e.event_level,
    e.event_date,
    SUM(CASE WHEN a.achievement_id IS NOT NULL THEN 1 ELSE 0 END) AS achievements_count,
    ROUND(AVG(a.points_awarded), 2) AS average_points
FROM portfolio.event e
INNER JOIN portfolio.event_type et
    ON e.event_type_id = et.event_type_id
LEFT JOIN portfolio.achievement a
    ON e.event_id = a.event_id
GROUP BY e.event_id, e.name, et.name, e.event_level, e.event_date
ORDER BY achievements_count DESC;


-- 7. Рейтинг школьников внутри каждого мероприятия по баллам:
-- название мероприятия, ФИО, тип мероприятия, сколько набрано баллов, ранг
SELECT
    e.name AS event_name,
    p.full_name,
    ak.name AS achievement_kind,
    a.points_awarded,
    RANK() OVER (
        PARTITION BY e.event_id
        ORDER BY a.points_awarded DESC
    ) AS rank_in_event
FROM portfolio.achievement a
INNER JOIN portfolio.person p ON a.person_id = p.person_id
INNER JOIN portfolio.event e ON a.event_id = e.event_id
INNER JOIN portfolio.achievement_kind ak ON a.kind_id = ak.kind_id
WHERE a.status = 'confirmed'
    AND p.person_type = 'school_student'
ORDER BY e.name, rank_in_event, p.full_name;


-- 8 Статистика подтверждённых достижений по типам мероприятий
-- id, тип мероприятия, формат, колво подтвержденных достижений, среднее колво баллов
SELECT
    et.event_type_id,
    et.name AS event_type_name,
    et.event_format,
    COUNT(*) AS confirmed_achievements_count,
    AVG(a.points_awarded) AS average_points
FROM portfolio.event_type et
INNER JOIN portfolio.event e ON et.event_type_id = e.event_type_id
INNER JOIN portfolio.achievement a ON e.event_id = a.event_id
INNER JOIN portfolio.person p ON a.person_id = p.person_id
WHERE a.status = 'confirmed'
    AND p.person_type = 'school_student'
GROUP BY et.event_type_id, et.name, et.event_format
ORDER BY confirmed_achievements_count DESC, average_points DESC;


-- 9 История изменения статусов достижений школьников
-- ФИО, id, когда изменено, старый и новый статусы, предыдущий записанный статус, кто изменил, заметка
SELECT
    p.full_name,
    a.achievement_id,
    cl.changed_at,
    cl.old_status,
    cl.new_status,
    LAG(cl.new_status) OVER (
        PARTITION BY cl.achievement_id
        ORDER BY cl.changed_at, cl.log_id
    ) AS previous_recorded_status,
    cl.actor_role,
    cl.note
FROM portfolio.change_log cl
INNER JOIN portfolio.achievement a ON cl.achievement_id = a.achievement_id
INNER JOIN portfolio.person p ON a.person_id = p.person_id
WHERE p.person_type = 'school_student'
ORDER BY a.achievement_id, cl.changed_at, cl.log_id;


-- 10 Сколько дней заяка ждет решения (только непотвержденные)
-- id, ФИО, тип достижения, дата подачи заявки, колво дней часов минут и секунд ожидания
SELECT
    a.achievement_id,
    p.full_name,
    ak.name AS achievement_kind,
    a.created_at,
    CURRENT_DATE - a.created_at AS waiting_days
FROM portfolio.achievement a
INNER JOIN portfolio.person p ON a.person_id = p.person_id
INNER JOIN portfolio.achievement_kind ak ON a.kind_id = ak.kind_id
WHERE a.status = 'pending'
ORDER BY waiting_days DESC, a.achievement_id;