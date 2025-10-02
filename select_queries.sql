-- Задание 2

-- 1. Название и продолжительность самого длительного трека
SELECT title, duration 
FROM Tracks 
WHERE duration = (SELECT MAX(duration) FROM Tracks);

-- 2. Название треков, продолжительность которых не менее 3,5 минут
SELECT title 
FROM Tracks 
WHERE duration >= 210;

-- 3. Названия сборников, вышедших в период с 2018 по 2020 год включительно
SELECT name 
FROM Collections 
WHERE release_year BETWEEN 2018 AND 2020;

-- 4. Исполнители, чьё имя состоит из одного слова
SELECT name 
FROM Artist 
WHERE name NOT LIKE '% %';

-- 5. Название треков, которые содержат слово «мой» или «my»
SELECT title 
FROM Tracks 
WHERE LOWER(title) LIKE '%мой%' OR LOWER(title) LIKE '%my%';

-- Задание 3

-- 1. Количество исполнителей в каждом жанре
SELECT g.name AS genre_name, COUNT(ag.artist_id) AS artist_count
FROM Genres g
LEFT JOIN Artist_Genre ag ON g.id = ag.genre_id
GROUP BY g.id, g.name
ORDER BY artist_count DESC;

-- 2. Количество треков, вошедших в альбомы 2019-2020 годов
SELECT COUNT(t.id) AS track_count
FROM Tracks t
JOIN Albums a ON t.album_id = a.id
WHERE a.release_year BETWEEN 2019 AND 2020;

-- 3. Средняя продолжительность треков по каждому альбому
SELECT a.title AS album_title, ROUND(AVG(t.duration), 2) AS avg_duration
FROM Albums a
JOIN Tracks t ON a.id = t.album_id
GROUP BY a.id, a.title
ORDER BY avg_duration DESC;

-- 4. Все исполнители, которые не выпустили альбомы в 2020 году
SELECT DISTINCT ar.name AS artist_name
FROM Artist ar
WHERE ar.id NOT IN (
    SELECT DISTINCT aa.artist_id
    FROM Album_Artist aa
    JOIN Albums al ON aa.album_id = al.id
    WHERE al.release_year = 2020
);

-- 5. Названия сборников, в которых присутствует конкретный исполнитель (выбираем Zivert)
SELECT DISTINCT c.name AS collection_name
FROM Collections c
JOIN Track_Collection tc ON c.id = tc.collection_id
JOIN Tracks t ON tc.track_id = t.id
JOIN Albums a ON t.album_id = a.id
JOIN Album_Artist aa ON a.id = aa.album_id
JOIN Artist ar ON aa.artist_id = ar.id
WHERE ar.name = 'Zivert';

-- Задание 4 

-- 1. Названия альбомов, в которых присутствуют исполнители более чем одного жанра
SELECT a.title AS album_title
FROM Albums a
JOIN Album_Artist aa ON a.id = aa.album_id
JOIN Artist ar ON aa.artist_id = ar.id
JOIN Artist_Genre ag ON ar.id = ag.artist_id
GROUP BY a.id, a.title
HAVING COUNT(DISTINCT ag.genre_id) > 1;

-- 2. Наименования треков, которые не входят в сборники
SELECT t.title AS track_title
FROM Tracks t
LEFT JOIN Track_Collection tc ON t.id = tc.track_id
WHERE tc.track_id IS NULL;

-- 3. Исполнитель или исполнители, написавшие самый короткий по продолжительности трек
SELECT ar.name AS artist_name, t.title AS track_title, t.duration
FROM Artist ar
JOIN Album_Artist aa ON ar.id = aa.artist_id
JOIN Albums al ON aa.album_id = al.id
JOIN Tracks t ON al.id = t.album_id
WHERE t.duration = (SELECT MIN(duration) FROM Tracks);

-- 4. Названия альбомов, содержащих наименьшее количество треков
SELECT a.title AS album_title, COUNT(t.id) AS track_count
FROM Albums a
JOIN Tracks t ON a.id = t.album_id
GROUP BY a.id, a.title
HAVING COUNT(t.id) = (
    SELECT COUNT(t2.id)
    FROM Albums a2
    JOIN Tracks t2 ON a2.id = t2.album_id
    GROUP BY a2.id
    ORDER BY COUNT(t2.id)
    LIMIT 1
);