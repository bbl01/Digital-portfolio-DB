-- Быстрый поиск достижений конкретного школьника (соединение с школьником)
CREATE INDEX index_achievement_person_id ON portfolio.achievement(person_id);

-- Поиск достижений по виду (соединение с видами достижений)
CREATE INDEX index_achievement_kind_id ON portfolio.achievement(kind_id);

-- Поиск достижений по мероприятию (соединение с мероприятиями)
CREATE INDEX index_achievement_event_id ON portfolio.achievement(event_id);

-- Очередь заявок на проверку (отсортированная по времени подачи)
CREATE INDEX index_achievement_pending ON portfolio.achievement(created_at)
WHERE status = 'pending';

-- История изменения статусов одного достижения по времени
CREATE INDEX index_change_log_achievement_changed ON portfolio.change_log(achievement_id, changed_at);

-- Поиск участников по направлению
CREATE INDEX index_interest_direction_id ON portfolio.person_direction_interest(direction_id);