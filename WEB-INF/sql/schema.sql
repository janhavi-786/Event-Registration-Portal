-- Events Portal MySQL schema
-- Ensure you have MySQL 8+ and adjust username/password in WEB-INF/classes/db.properties

CREATE DATABASE IF NOT EXISTS events_portal CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE events_portal;

-- Users
CREATE TABLE IF NOT EXISTS users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(64) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Events
CREATE TABLE IF NOT EXISTS events (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  category VARCHAR(80) NOT NULL,
  description TEXT,
  event_date DATE NOT NULL,
  event_time TIME NULL,
  venue VARCHAR(200),
  price DECIMAL(10,2) NOT NULL DEFAULT 0,
  image_url VARCHAR(500),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_events_date (event_date)
) ENGINE=InnoDB;

-- Registrations
CREATE TABLE IF NOT EXISTS registrations (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  reg_code VARCHAR(32) NOT NULL UNIQUE,
  event_id BIGINT NOT NULL,
  user_id BIGINT NULL,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(190) NOT NULL,
  mobile VARCHAR(30),
  college VARCHAR(200),
  notes VARCHAR(500),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reg_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_reg_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_reg_event (event_id),
  INDEX idx_reg_user (user_id)
) ENGINE=InnoDB;

-- Feedback
CREATE TABLE IF NOT EXISTS feedback (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  reg_code VARCHAR(32) NOT NULL,
  event_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  rating INT NULL,
  comments TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_feedback_reg UNIQUE (reg_code),
  CONSTRAINT fk_fb_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_fb_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Sample events (optional)
INSERT INTO events (title,category,description,event_date,event_time,venue,price,image_url)
VALUES
  ('Full-Stack Bootcamp','Workshop','Hands-on bootcamp','2025-11-20','10:00:00','Campus Hall A',0,'https://picsum.photos/seed/ev1/800/400'),
  ('AI for Everyone','Seminar','Intro to AI','2025-12-01','11:00:00','Auditorium',0,'https://picsum.photos/seed/ev2/800/400'),
  ('Hackathon 2025','Competition','24-hour coding challenge','2025-12-15',NULL,'Lab Complex',0,'https://picsum.photos/seed/ev3/800/400')
ON DUPLICATE KEY UPDATE title=VALUES(title);

-- Create an admin user if it doesn't exist. Password will be stored as SHA-256 hex using MySQL's SHA2()
-- Change the 'admin' password below to whatever you want (the plain text is hashed by SHA2 on insert).
INSERT INTO users (name, email, password_hash)
SELECT 'Admin', 'admin@example.com', SHA2('admin', 256)
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'admin@example.com');
