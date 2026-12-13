/*============================================================
 * NAME: GREYSON KNIPPEL
 * ASSIGN: PROJECT STEP 3
 * COURSE: CPSC 321, Fall 2026
 * DESC: tables for the steam library value and backlog tracker, from the step 2 ER diagram
 *============================================================*/


DROP TABLE IF EXISTS price_record;
DROP TABLE IF EXISTS backlog_entry;
DROP TABLE IF EXISTS purchase;
DROP TABLE IF EXISTS game_genre;
DROP TABLE IF EXISTS game_tag;
DROP TABLE IF EXISTS game;
DROP TABLE IF EXISTS genre;
DROP TABLE IF EXISTS tag;
DROP TABLE IF EXISTS publisher;
DROP TABLE IF EXISTS developer;
DROP TABLE IF EXISTS app_user;


-- app_user: an account in the application
-- steam_id is optional since users can also enter playtime manually
CREATE TABLE app_user (
    user_id SERIAL NOT NULL,
    username VARCHAR(30) NOT NULL,
    email VARCHAR(100) NOT NULL,
    steam_id CHAR(17),
    PRIMARY KEY (user_id),
    UNIQUE (username),
    UNIQUE (email),
    UNIQUE (steam_id)
);
-- developer: a studio that develops games
CREATE TABLE developer (
    dev_id SERIAL NOT NULL,
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (dev_id),
    UNIQUE (name)
);
-- publisher: a company that publishes games
CREATE TABLE publisher (
    pub_id SERIAL NOT NULL,
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (pub_id),
    UNIQUE (name)
);
-- tag: a user defined steam tag, like FPS, RPG, rougelike
CREATE TABLE tag (
    tag_id SERIAL NOT NULL,
    name VARCHAR(50) NOT NULL,
    PRIMARY KEY (tag_id),
    UNIQUE (name)
);
-- genre: a steam store genre like horror, action, etc.
CREATE TABLE genre (
    genre_id SERIAL NOT NULL,
    name VARCHAR(50) NOT NULL,
    PRIMARY KEY (genre_id),
    UNIQUE (name)
);
-- game: a steam catalog game, keyed by its steam app id. each game has
-- one main developer and one publisher (the 1..1 sides of developed_by
-- and published_by)
CREATE TABLE game (
    app_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    release_date DATE,
    review_pct INT,
    on_windows BOOLEAN NOT NULL DEFAULT TRUE,
    on_mac BOOLEAN NOT NULL DEFAULT FALSE,
    on_linux BOOLEAN NOT NULL DEFAULT FALSE,
    dev_id INT NOT NULL,
    pub_id INT NOT NULL,
    PRIMARY KEY (app_id),
    FOREIGN KEY (dev_id) REFERENCES developer (dev_id),
    FOREIGN KEY (pub_id) REFERENCES publisher (pub_id),
    CHECK (app_id > 0),
    CHECK (review_pct >= 0 AND review_pct <= 100)
);
-- game_tag: the tagged relationship (many to many)
CREATE TABLE game_tag (
    app_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (app_id, tag_id),
    FOREIGN KEY (app_id) REFERENCES game (app_id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tag (tag_id) ON DELETE CASCADE
);
-- game_genre: the in_genre relationship (many to many)
CREATE TABLE game_genre (
    app_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (app_id, genre_id),
    FOREIGN KEY (app_id) REFERENCES game (app_id) ON DELETE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES genre (genre_id) ON DELETE CASCADE
);
-- purchase: the owns relationship (many to many). a user owns a game at
-- most once so (user_id, app_id) is the key
CREATE TABLE purchase (
    user_id INT NOT NULL,
    app_id INT NOT NULL,
    price_paid NUMERIC(6, 2) NOT NULL,
    purchase_date DATE NOT NULL,
    hours_played NUMERIC(7, 1) NOT NULL DEFAULT 0,
    PRIMARY KEY (user_id, app_id),
    FOREIGN KEY (user_id) REFERENCES app_user (user_id) ON DELETE CASCADE,
    FOREIGN KEY (app_id) REFERENCES game (app_id),
    CHECK (price_paid >= 0),
    CHECK (hours_played >= 0)
);
-- backlog_entry: the backlogs relationship (many to many) it references
-- purchase instead of app_user and game separately, so a user can only
-- backlog a game they own. deleting a purchase (UC1) also deletes its
-- backlog entry, but deleting a backlog entry (UC4) keeps the purchase
CREATE TABLE backlog_entry (
    user_id INT NOT NULL,
    app_id INT NOT NULL,
    priority INT NOT NULL DEFAULT 3,
    status VARCHAR(10) NOT NULL DEFAULT 'backlog',
    date_added DATE NOT NULL DEFAULT CURRENT_DATE,
    target_date DATE,
    completed_date DATE,
    PRIMARY KEY (user_id, app_id),
    FOREIGN KEY (user_id, app_id) REFERENCES purchase (user_id, app_id)
        ON DELETE CASCADE,
    CHECK (priority >= 1 AND priority <= 5),
    CHECK (status = 'backlog' OR status = 'playing'
           OR status = 'completed' OR status = 'dropped'),
    CHECK (target_date IS NULL OR target_date >= date_added),
    -- a completion date is recorded exactly when the game is completed
    CHECK ((status = 'completed' AND completed_date IS NOT NULL)
           OR (status <> 'completed' AND completed_date IS NULL)),
    CHECK (completed_date IS NULL OR completed_date >= date_added)
);
-- price_record: weak entity, identified by its game plus recorded_date
CREATE TABLE price_record (
    app_id INT NOT NULL,
    recorded_date DATE NOT NULL,
    price NUMERIC(6, 2) NOT NULL,
    PRIMARY KEY (app_id, recorded_date),
    FOREIGN KEY (app_id) REFERENCES game (app_id) ON DELETE CASCADE,
    CHECK (price >= 0)
);
