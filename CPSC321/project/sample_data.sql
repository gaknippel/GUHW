/*============================================================
 * NAME: GREYSON KNIPPEL
 * ASSIGN: PROJECT STEP 3
 * COURSE: CPSC 321, Fall 2026
 * DESC: small sample data set for testing the step 3 use case.
 *       app ids and titles are real steam games; review scores,
 *       prices paid, and hours played are sample values. run
 *       schema.sql first
 *============================================================*/


INSERT INTO app_user (username, email, steam_id) VALUES
    ('greyson', 'greyson@example.com', '76561198000000001'),
    ('alex', 'alex@example.com', '76561198000000002'),
    ('sam', 'sam@example.com', NULL);

INSERT INTO developer (name) VALUES
    ('Supergiant Games'), ('Team Cherry'), ('ConcernedApe'),
    ('Maddy Makes Games'), ('Motion Twin'), ('Mega Crit'),
    ('CD PROJEKT RED'), ('FromSoftware'), ('Larian Studios'), ('ZA/UM'),
    ('LocalThunk'), ('poncle'), ('Hopoo Games'), ('Moon Studios'),
    ('Rockstar Games'), ('Daniel Mullins Games'), ('The Game Kitchen'),
    ('Valve');

INSERT INTO publisher (name) VALUES
    ('Supergiant Games'), ('Team Cherry'), ('ConcernedApe'),
    ('Maddy Makes Games'), ('Motion Twin'), ('Mega Crit'),
    ('CD PROJEKT RED'), ('Bandai Namco Entertainment'), ('Larian Studios'),
    ('ZA/UM'), ('Playstack'), ('poncle'), ('Gearbox Publishing'),
    ('Xbox Game Studios'), ('Rockstar Games'), ('Devolver Digital'),
    ('Team17'), ('Valve');

INSERT INTO genre (name) VALUES
    ('Action'), ('Adventure'), ('Casual'), ('Indie'), ('RPG'),
    ('Simulation'), ('Strategy');

INSERT INTO tag (name) VALUES
    ('Roguelike'), ('Metroidvania'), ('Souls-like'), ('Difficult'),
    ('2D'), ('Pixel Graphics'), ('Great Soundtrack'), ('Open World'),
    ('Story Rich'), ('RPG'), ('First-Person'), ('Sci-fi'),
    ('Deckbuilding'), ('Card Game'), ('Relaxing'), ('Multiplayer'),
    ('Platformer'), ('Turn-Based'), ('Puzzle'), ('Farming Sim');

-- games look up their developer and publisher ids by name
INSERT INTO game (app_id, title, release_date, review_pct, on_windows,
                  on_mac, on_linux, dev_id, pub_id)
SELECT v.app_id, v.title, v.release_date::DATE, v.review_pct, v.win,
       v.mac, v.lin, d.dev_id, p.pub_id
  FROM (VALUES
    (1145360, 'Hades', '2020-09-17', 98, TRUE, TRUE, FALSE, 'Supergiant Games', 'Supergiant Games'),
    (1145350, 'Hades II', '2025-09-25', 95, TRUE, TRUE, FALSE, 'Supergiant Games', 'Supergiant Games'),
    (367520, 'Hollow Knight', '2017-02-24', 97, TRUE, TRUE, TRUE, 'Team Cherry', 'Team Cherry'),
    (413150, 'Stardew Valley', '2016-02-26', 98, TRUE, TRUE, TRUE, 'ConcernedApe', 'ConcernedApe'),
    (504230, 'Celeste', '2018-01-25', 97, TRUE, TRUE, TRUE, 'Maddy Makes Games', 'Maddy Makes Games'),
    (588650, 'Dead Cells', '2018-08-06', 96, TRUE, TRUE, TRUE, 'Motion Twin', 'Motion Twin'),
    (646570, 'Slay the Spire', '2019-01-23', 97, TRUE, TRUE, TRUE, 'Mega Crit', 'Mega Crit'),
    (1091500, 'Cyberpunk 2077', '2020-12-09', 86, TRUE, FALSE, FALSE, 'CD PROJEKT RED', 'CD PROJEKT RED'),
    (1245620, 'ELDEN RING', '2022-02-24', 93, TRUE, FALSE, FALSE, 'FromSoftware', 'Bandai Namco Entertainment'),
    (1086940, 'Baldur''s Gate 3', '2023-08-03', 96, TRUE, TRUE, FALSE, 'Larian Studios', 'Larian Studios'),
    (632470, 'Disco Elysium', '2019-10-15', 92, TRUE, TRUE, FALSE, 'ZA/UM', 'ZA/UM'),
    (2379780, 'Balatro', '2024-02-20', 97, TRUE, TRUE, FALSE, 'LocalThunk', 'Playstack'),
    (1794680, 'Vampire Survivors', '2022-10-20', 98, TRUE, TRUE, TRUE, 'poncle', 'poncle'),
    (632360, 'Risk of Rain 2', '2020-08-11', 92, TRUE, FALSE, FALSE, 'Hopoo Games', 'Gearbox Publishing'),
    (1057090, 'Ori and the Will of the Wisps', '2020-03-10', 95, TRUE, FALSE, FALSE, 'Moon Studios', 'Xbox Game Studios'),
    (1174180, 'Red Dead Redemption 2', '2019-12-05', 90, TRUE, FALSE, FALSE, 'Rockstar Games', 'Rockstar Games'),
    (1092790, 'Inscryption', '2021-10-19', 95, TRUE, TRUE, TRUE, 'Daniel Mullins Games', 'Devolver Digital'),
    (774361, 'Blasphemous', '2019-09-10', 89, TRUE, TRUE, TRUE, 'The Game Kitchen', 'Team17'),
    (620, 'Portal 2', '2011-04-18', 98, TRUE, TRUE, TRUE, 'Valve', 'Valve')
  ) AS v (app_id, title, release_date, review_pct, win, mac, lin, dev, pub)
  JOIN developer d ON d.name = v.dev
  JOIN publisher p ON p.name = v.pub;

INSERT INTO game_genre (app_id, genre_id)
SELECT v.app_id, g.genre_id
  FROM (VALUES
    (1145360, 'Action'), (1145360, 'Indie'), (1145360, 'RPG'),
    (1145350, 'Action'), (1145350, 'Indie'), (1145350, 'RPG'),
    (367520, 'Action'), (367520, 'Adventure'), (367520, 'Indie'),
    (413150, 'Indie'), (413150, 'RPG'), (413150, 'Simulation'),
    (504230, 'Action'), (504230, 'Adventure'), (504230, 'Indie'),
    (588650, 'Action'), (588650, 'Indie'),
    (646570, 'Indie'), (646570, 'Strategy'),
    (1091500, 'Action'), (1091500, 'RPG'),
    (1245620, 'Action'), (1245620, 'RPG'),
    (1086940, 'Adventure'), (1086940, 'RPG'), (1086940, 'Strategy'),
    (632470, 'RPG'),
    (2379780, 'Indie'), (2379780, 'Strategy'),
    (1794680, 'Action'), (1794680, 'Casual'), (1794680, 'Indie'),
    (632360, 'Action'), (632360, 'Indie'),
    (1057090, 'Action'), (1057090, 'Adventure'),
    (1174180, 'Action'), (1174180, 'Adventure'),
    (1092790, 'Adventure'), (1092790, 'Indie'), (1092790, 'Strategy'),
    (774361, 'Action'), (774361, 'Adventure'), (774361, 'Indie'),
    (620, 'Action'), (620, 'Adventure')
  ) AS v (app_id, name)
  JOIN genre g ON g.name = v.name;

INSERT INTO game_tag (app_id, tag_id)
SELECT v.app_id, t.tag_id
  FROM (VALUES
    (1145360, 'Roguelike'), (1145360, 'Great Soundtrack'), (1145360, 'Difficult'),
    (1145350, 'Roguelike'), (1145350, 'Great Soundtrack'), (1145350, 'Difficult'),
    (367520, 'Metroidvania'), (367520, 'Souls-like'), (367520, 'Difficult'),
    (367520, '2D'), (367520, 'Great Soundtrack'),
    (413150, 'Farming Sim'), (413150, 'Relaxing'), (413150, 'Pixel Graphics'),
    (413150, 'Multiplayer'),
    (504230, 'Platformer'), (504230, 'Difficult'), (504230, 'Pixel Graphics'),
    (504230, '2D'), (504230, 'Great Soundtrack'),
    (588650, 'Roguelike'), (588650, 'Metroidvania'), (588650, 'Pixel Graphics'),
    (588650, 'Difficult'), (588650, '2D'),
    (646570, 'Roguelike'), (646570, 'Deckbuilding'), (646570, 'Card Game'),
    (646570, 'Difficult'),
    (1091500, 'Open World'), (1091500, 'RPG'), (1091500, 'Sci-fi'),
    (1091500, 'Story Rich'), (1091500, 'First-Person'),
    (1245620, 'Souls-like'), (1245620, 'Open World'), (1245620, 'Difficult'),
    (1245620, 'RPG'),
    (1086940, 'RPG'), (1086940, 'Story Rich'), (1086940, 'Turn-Based'),
    (1086940, 'Multiplayer'),
    (632470, 'RPG'), (632470, 'Story Rich'), (632470, 'Great Soundtrack'),
    (2379780, 'Roguelike'), (2379780, 'Deckbuilding'), (2379780, 'Card Game'),
    (2379780, 'Pixel Graphics'), (2379780, 'Relaxing'),
    (1794680, 'Roguelike'), (1794680, 'Pixel Graphics'), (1794680, '2D'),
    (632360, 'Roguelike'), (632360, 'Multiplayer'),
    (1057090, 'Metroidvania'), (1057090, 'Platformer'), (1057090, 'Great Soundtrack'),
    (1057090, 'Story Rich'),
    (1174180, 'Open World'), (1174180, 'Story Rich'),
    (1092790, 'Card Game'), (1092790, 'Deckbuilding'), (1092790, 'Roguelike'),
    (1092790, 'Story Rich'),
    (774361, 'Metroidvania'), (774361, 'Souls-like'), (774361, 'Pixel Graphics'),
    (774361, 'Difficult'), (774361, '2D'),
    (620, 'Puzzle'), (620, 'First-Person'), (620, 'Sci-fi'), (620, 'Story Rich'),
    (620, 'Multiplayer')
  ) AS v (app_id, name)
  JOIN tag t ON t.name = v.name;

-- purchases look up the user id by username
INSERT INTO purchase (user_id, app_id, price_paid, purchase_date, hours_played)
SELECT u.user_id, v.app_id, v.price_paid, v.purchase_date::DATE, v.hours
  FROM (VALUES
    ('greyson', 1145360, 12.49, '2021-06-24', 142.5),
    ('greyson', 367520, 7.49, '2020-11-26', 61.0),
    ('greyson', 413150, 14.99, '2019-03-10', 88.0),
    ('greyson', 504230, 4.99, '2021-11-25', 2.5),
    ('greyson', 588650, 12.49, '2022-06-20', 34.0),
    ('greyson', 646570, 12.49, '2020-07-01', 210.0),
    ('greyson', 1091500, 59.99, '2020-12-10', 6.5),
    ('greyson', 1245620, 59.99, '2022-02-25', 8.0),
    ('greyson', 1086940, 59.99, '2023-08-05', 95.0),
    ('greyson', 632470, 19.99, '2022-11-25', 1.5),
    ('greyson', 2379780, 14.99, '2024-03-01', 75.5),
    ('greyson', 1174180, 23.99, '2023-11-22', 0.0),
    ('greyson', 620, 0.99, '2018-06-25', 12.0),
    ('greyson', 1794680, 4.99, '2022-12-01', 40.0),
    ('alex', 1145360, 24.99, '2020-09-20', 35.0),
    ('alex', 1245620, 47.99, '2022-11-24', 160.0),
    ('alex', 632360, 24.99, '2020-08-15', 3.0),
    ('alex', 1092790, 9.99, '2023-06-30', 14.0),
    ('alex', 774361, 6.24, '2024-07-04', 0.0),
    ('sam', 413150, 14.99, '2020-04-01', 300.0),
    ('sam', 1057090, 29.99, '2021-12-20', 4.0),
    ('sam', 2379780, 14.99, '2024-06-27', 0.0)
  ) AS v (username, app_id, price_paid, purchase_date, hours)
  JOIN app_user u ON u.username = v.username;

INSERT INTO backlog_entry (user_id, app_id, priority, status, date_added,
                           target_date, completed_date)
SELECT u.user_id, v.app_id, v.priority, v.status, v.date_added::DATE,
       v.target_date::DATE, v.completed_date::DATE
  FROM (VALUES
    ('greyson', 1174180, 4, 'backlog', '2023-11-22', NULL, NULL),
    ('greyson', 632470, 3, 'backlog', '2022-11-25', '2026-12-31', NULL),
    ('greyson', 504230, 2, 'playing', '2021-11-25', NULL, NULL),
    ('greyson', 1091500, 1, 'dropped', '2020-12-10', NULL, NULL),
    ('greyson', 367520, 5, 'completed', '2020-11-26', NULL, '2021-03-14'),
    ('alex', 774361, 4, 'backlog', '2024-07-04', NULL, NULL),
    ('alex', 632360, 2, 'backlog', '2020-08-15', NULL, NULL),
    ('sam', 2379780, 5, 'backlog', '2024-06-27', '2026-12-25', NULL),
    ('sam', 1057090, 3, 'playing', '2021-12-20', NULL, NULL)
  ) AS v (username, app_id, priority, status, date_added, target_date,
          completed_date)
  JOIN app_user u ON u.username = v.username;

INSERT INTO price_record (app_id, recorded_date, price) VALUES
    (1145360, '2026-10-01', 24.99), (1145360, '2026-11-01', 9.99),
    (1145350, '2026-10-01', 29.99), (1145350, '2026-11-01', 29.99),
    (367520, '2026-10-01', 14.99), (367520, '2026-11-01', 7.49),
    (413150, '2026-10-01', 14.99), (413150, '2026-11-01', 14.99),
    (504230, '2026-10-01', 19.99), (504230, '2026-11-01', 4.99),
    (588650, '2026-10-01', 24.99), (588650, '2026-11-01', 12.49),
    (646570, '2026-10-01', 24.99), (646570, '2026-11-01', 24.99),
    (1091500, '2026-10-01', 59.99), (1091500, '2026-11-01', 29.99),
    (1245620, '2026-10-01', 59.99), (1245620, '2026-11-01', 39.59),
    (1086940, '2026-10-01', 59.99), (1086940, '2026-11-01', 47.99),
    (632470, '2026-10-01', 39.99), (632470, '2026-11-01', 9.99),
    (2379780, '2026-10-01', 14.99), (2379780, '2026-11-01', 14.99),
    (1794680, '2026-10-01', 4.99), (1794680, '2026-11-01', 2.99),
    (632360, '2026-10-01', 24.99), (632360, '2026-11-01', 24.99),
    (1057090, '2026-10-01', 29.99), (1057090, '2026-11-01', 7.49),
    (1174180, '2026-10-01', 59.99), (1174180, '2026-11-01', 19.79),
    (1092790, '2026-10-01', 19.99), (1092790, '2026-11-01', 9.99),
    (774361, '2026-10-01', 24.99), (774361, '2026-11-01', 6.24),
    (620, '2026-10-01', 9.99), (620, '2026-11-01', 0.99);
