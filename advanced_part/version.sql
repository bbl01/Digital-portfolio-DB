-- версионность SCD 4

-- таблица для хранения предыдущих версий
CREATE TABLE IF NOT EXISTS portfolio.achievement_kind_history (
    history_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    kind_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(30) NOT NULL,
    base_points INTEGER NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL DEFAULT CURRENT_DATE
);


-- функция для сохранения старой версии
CREATE OR REPLACE FUNCTION portfolio.save_kind_version()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO portfolio.achievement_kind_history
        (kind_id, name, category, base_points, valid_from, valid_to)
    VALUES
        (OLD.kind_id, OLD.name, OLD.category, OLD.base_points, OLD.valid_from, CURRENT_DATE);

    NEW.valid_from := CURRENT_DATE;

    RETURN NEW;
END;
$$;


-- триггер для сохранения версии при обновлении
CREATE TRIGGER trigger_kind_save_version
BEFORE UPDATE
ON portfolio.achievement_kind
FOR EACH ROW
EXECUTE FUNCTION portfolio.save_kind_version();


-- пример (меняем баллы за первый вид достижения)
UPDATE portfolio.achievement_kind
SET base_points = base_points + 5
WHERE kind_id = 1;

-- новая версия
SELECT * FROM portfolio.achievement_kind WHERE kind_id = 1;

-- старая версия
SELECT * FROM portfolio.achievement_kind_history WHERE kind_id = 1;
