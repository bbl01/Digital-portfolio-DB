DROP SCHEMA IF EXISTS portfolio CASCADE;
CREATE SCHEMA portfolio;

-- 1
CREATE TABLE portfolio.school (
    school_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    school_type VARCHAR(20) NOT NULL CHECK (school_type IN ('school','lyceum','gymnasium','college')),
    CONSTRAINT uq_snc UNIQUE (name, city) 
);

-- 2
CREATE TABLE portfolio.study_direction (
    direction_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    institute VARCHAR(255) NOT NULL,
    degree_level VARCHAR(20) NOT NULL CHECK (degree_level IN ('bachelor','specialist','master'))
);

-- 3
CREATE TABLE portfolio.achievement_kind (
    kind_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(30) NOT NULL CHECK (category IN ('olympiad','hackathon','conference','publication','competition','other')),
    base_points INT NOT NULL CHECK (base_points >= 0),
    valid_from DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT uq_aknc UNIQUE (name, category)  
);

-- 4
CREATE TABLE portfolio.event_type (
    event_type_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    event_format VARCHAR(20) NOT NULL CHECK (event_format IN ('online','offline','hybrid')),
    description TEXT NOT NULL,
    is_team BOOLEAN NOT NULL,
    is_individual BOOLEAN NOT NULL,
    prize_places INT NOT NULL DEFAULT 0 CHECK (prize_places >= 0),
    duration_days INT NOT NULL CHECK (duration_days > 0),
    CONSTRAINT ef_check CHECK (is_team OR is_individual)
);

-- 5
CREATE TABLE portfolio.person (
    person_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    phone VARCHAR(16) UNIQUE CHECK (phone ~ '^\+[0-9]{11,15}$'),
    birth_date DATE CHECK (birth_date >= DATE '1900-01-01'),
    person_type VARCHAR(20) NOT NULL CHECK (person_type IN ('school_student','university_student')),
    school_id INT REFERENCES portfolio.school(school_id) ON DELETE SET NULL,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 6
CREATE TABLE portfolio.person_direction_interest (
    person_id INT NOT NULL,
    direction_id INT NOT NULL,
    priority INT NOT NULL CHECK (priority BETWEEN 1 AND 5),
    PRIMARY KEY (person_id, direction_id),
    CONSTRAINT fk_interest_person FOREIGN KEY (person_id) REFERENCES portfolio.person(person_id) ON DELETE CASCADE,
    CONSTRAINT fk_interest_direction FOREIGN KEY (direction_id) REFERENCES portfolio.study_direction(direction_id) ON DELETE CASCADE,
    CONSTRAINT uq_ip_priority UNIQUE (person_id, priority)
);

-- 7
CREATE TABLE portfolio.event (
    event_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    event_type_id INT NOT NULL REFERENCES portfolio.event_type(event_type_id) ON DELETE NO ACTION,
    event_level VARCHAR(20) NOT NULL CHECK (event_level IN ('районный','городской','региональный','всероссийский','международный')),
    event_date DATE NOT NULL
);

-- 8
CREATE TABLE portfolio.achievement (
    achievement_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    person_id INT NOT NULL REFERENCES portfolio.person(person_id) ON DELETE CASCADE,
    kind_id INT NOT NULL REFERENCES portfolio.achievement_kind(kind_id) ON DELETE NO ACTION,
    event_id INT REFERENCES portfolio.event(event_id) ON DELETE NO ACTION,
    achieved_date DATE NOT NULL,
    place INT CHECK (place IS NULL OR place > 0),
    points_awarded INT NOT NULL DEFAULT 0 CHECK (points_awarded >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','confirmed','rejected')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 9
CREATE TABLE portfolio.achievement_direction (
    achievement_id INT NOT NULL,
    direction_id  INT NOT NULL,
    PRIMARY KEY (achievement_id, direction_id),
    CONSTRAINT fk_achdir_achievement FOREIGN KEY (achievement_id) REFERENCES portfolio.achievement(achievement_id) ON DELETE CASCADE,
    CONSTRAINT fk_achdir_direction FOREIGN KEY (direction_id) REFERENCES portfolio.study_direction(direction_id) ON DELETE CASCADE
);

-- 10
CREATE TABLE portfolio.change_log (
    log_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    achievement_id INT NOT NULL REFERENCES portfolio.achievement(achievement_id) ON DELETE CASCADE,
    old_status VARCHAR(20) CHECK (old_status IS NULL OR old_status IN ('pending','confirmed','rejected')),
    new_status VARCHAR(20) NOT NULL CHECK (new_status IN ('pending','confirmed','rejected')),
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actor_role VARCHAR(20) NOT NULL CHECK (actor_role IN ('user','university','system')),
    note TEXT,
    CONSTRAINT chk_stch_dif CHECK (old_status IS DISTINCT FROM new_status)
)