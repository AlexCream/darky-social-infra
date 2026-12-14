SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET character_set_connection=utf8mb4;

CREATE DATABASE IF NOT EXISTS darky CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS darky_dev CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'darky'@'%' IDENTIFIED BY 'CHANGE_ME';
CREATE USER IF NOT EXISTS 'darky'@'localhost' IDENTIFIED BY 'CHANGE_ME';

USE darky;
USE darky_dev;

-- #######################################################
--                     USUARIOS Y ROLES
-- #######################################################

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    pass_hash VARCHAR(255) NOT NULL,
    date_register DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    user_status BOOLEAN DEFAULT TRUE,   
    verified BOOLEAN DEFAULT FALSE 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    rolename VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE user_roles (
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE verification (
    id INT PRIMARY KEY, 
    token VARCHAR(6) NOT NULL,
    date_register DATE NOT NULL,
    FOREIGN KEY (id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- #######################################################
--                      PERFILES
-- #######################################################

CREATE TABLE profile (
    user_id INT PRIMARY KEY, 
    username VARCHAR(50) NOT NULL UNIQUE,
    profilepicture VARCHAR(100),
    biography VARCHAR(500),
    notifications BOOLEAN DEFAULT TRUE,
    public BOOLEAN DEFAULT TRUE,
    modeview BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- #######################################################
--                          SESIONES
-- #######################################################

CREATE TABLE sessions (
    token CHAR(43) PRIMARY KEY,
    data BLOB,
    expiry TIMESTAMP(6),
    INDEX sessions_expiry_idx (expiry)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE followers (
    user_id_follows INT NOT NULL,
    user_id_followed INT NOT NULL,
    PRIMARY KEY (user_id_follows, user_id_followed),
    FOREIGN KEY (user_id_follows) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id_followed) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,       
    type VARCHAR(50) NOT NULL,   
    source_id INT,               
    reference_id VARCHAR(24),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- #######################################################
--                          POSTS
-- #######################################################

CREATE TABLE posts (
    id VARCHAR(24) PRIMARY KEY, 
    date_created DATETIME NOT NULL,
    date_modified DATETIME NOT NULL,
    post_status BOOLEAN DEFAULT TRUE,
    eliminated BOOLEAN DEFAULT FALSE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE created_post (
    user_id INT NOT NULL,
    post_id VARCHAR(24) NOT NULL,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- #######################################################
--              Bookmarks, Reactions, Tags
-- #######################################################

CREATE TABLE bookmarks (
    user_id INT NOT NULL,
    post_id VARCHAR(24) NOT NULL,
    date_saved DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reactions (
    user_id INT NOT NULL,
    post_id VARCHAR(24) NOT NULL,
    stars INT NOT NULL,
    UNIQUE KEY unique_user_post (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tags (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tag_post (
    tag_id INT NOT NULL,
    post_id VARCHAR(24) NOT NULL,
    PRIMARY KEY (tag_id, post_id),
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- #######################################################
--                  REPORTES
-- #######################################################

CREATE TABLE report_type (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(50) NOT NULL,
    rep_priority INT NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reports (
    id INT AUTO_INCREMENT PRIMARY KEY, 
    user_reported_id INT NOT NULL,     
    post_id VARCHAR(24) NOT NULL,
    type_id INT NOT NULL,
    date_reported DATETIME DEFAULT CURRENT_TIMESTAMP,
    report_state ENUM('pending', 'resolved', 'ignored') NOT NULL DEFAULT 'pending',
    actions_taken VARCHAR(500) NULL,
    admin_id INT NULL,
    
    FOREIGN KEY (user_reported_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    FOREIGN KEY (type_id) REFERENCES report_type(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE SET NULL
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- #######################################################

INSERT INTO roles (rolename) VALUES ('admin'), ('user');


GRANT SELECT, UPDATE, DELETE, INSERT ON darky.* to 'darky'@'%';
GRANT SELECT, UPDATE, DELETE, INSERT ON darky.* to 'darky'@'localhost';
GRANT SELECT, UPDATE, DELETE, INSERT ON darky_dev.* to 'darky'@'%';
GRANT SELECT, UPDATE, DELETE, INSERT ON darky_dev.* to 'darky'@'localhost';

FLUSH PRIVILEGES;

