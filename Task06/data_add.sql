PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

INSERT INTO users (name, email, gender, register_date, occupation)
VALUES
    ('Sofya Zabolotnaya', 'zabolotnaya.sa@yahoo.com', 'female', datetime('now'), 'student'),
    ('Mikhail Malinovskiy', 'neighbor1@yahoo.com', 'male', datetime('now'), 'student'),
    ('Nadezhda Denisova', 'neighbor2@yahoo.com', 'female', datetime('now'), 'student'),
    ('Danil Petrov', 'neighbor3@yahoo.com', 'male', datetime('now'), 'student'),
    ('Natasha Ivanova', 'neighbor4@yahoo.com', 'female', datetime('now'), 'student');

INSERT OR IGNORE INTO genres (name)
VALUES
    ('Horror'),
    ('Sci-Fi'),
    ('Drama');

INSERT INTO movies (title, year)
VALUES
    ('Terrifier', 2016),
    ('The Maze Runner', 2014),
    ('My Neighbor', 2025);

INSERT OR IGNORE INTO movie_genres (movie_id, genre_id)
SELECT m.id, g.id
FROM movies m
JOIN genres g ON g.name = 'Horror'
WHERE m.title = 'Terrifier';

INSERT OR IGNORE INTO movie_genres (movie_id, genre_id)
SELECT m.id, g.id
FROM movies m
JOIN genres g ON g.name = 'Sci-Fi'
WHERE m.title = 'The Maze Runner';

INSERT OR IGNORE INTO movie_genres (movie_id, genre_id)
SELECT m.id, g.id
FROM movies m
JOIN genres g ON g.name = 'Drama'
WHERE m.title = 'My Neighbor';

INSERT INTO ratings (user_id, movie_id, rating, timestamp)
SELECT u.id, m.id, 5.0, CAST(strftime('%s', 'now') AS INTEGER)
FROM users u
JOIN movies m ON m.title = 'Terrifier'
WHERE u.email = 'zabolotnaya.sa@yahoo.com';

INSERT INTO ratings (user_id, movie_id, rating, timestamp)
SELECT u.id, m.id, 4.5, CAST(strftime('%s', 'now') AS INTEGER)
FROM users u
JOIN movies m ON m.title = 'The Maze Runner'
WHERE u.email = 'zabolotnaya.sa@yahoo.com';

INSERT INTO ratings (user_id, movie_id, rating, timestamp)
SELECT u.id, m.id, 5.0, CAST(strftime('%s', 'now') AS INTEGER)
FROM users u
JOIN movies m ON m.title = 'My Neighbor'
WHERE u.email = 'zabolotnaya.sa@yahoo.com';

COMMIT;