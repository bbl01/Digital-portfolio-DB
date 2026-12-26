copy portfolio.school (school_id,name,city,school_type) FROM 'D:\GITHUB\Digital-portfolio-DB\data\school.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.study_direction (direction_id,code,name,institute,degree_level) FROM 'D:\GITHUB\Digital-portfolio-DB\data\study_direction.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.achievement_kind (kind_id,name,category,base_points,valid_from) FROM 'D:\GITHUB\Digital-portfolio-DB\data\achievement_kind.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.event_type (event_type_id,name,event_format,description,is_team,is_individual,prize_places,duration_days) FROM 'D:\GITHUB\Digital-portfolio-DB\data\event_type.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.person (person_id,full_name,email,phone,birth_date,person_type,school_id,registration_date) FROM 'D:\GITHUB\Digital-portfolio-DB\data\person.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.person_direction_interest (person_id,direction_id,priority) FROM 'D:\GITHUB\Digital-portfolio-DB\data\person_direction_interest.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.event (event_id,name,event_type_id,event_level,event_date) FROM 'D:\GITHUB\Digital-portfolio-DB\data\event.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.achievement (achievement_id,person_id,kind_id,event_id,achieved_date,place,points_awarded,status,created_at) FROM 'D:\GITHUB\Digital-portfolio-DB\data\achievement.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.achievement_direction (achievement_id,direction_id) FROM 'D:\GITHUB\Digital-portfolio-DB\data\achievement_direction.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
copy portfolio.change_log (log_id,achievement_id,old_status,new_status,changed_at,actor_role,note) FROM 'D:\GITHUB\Digital-portfolio-DB\data\change_log.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

