/*============================================================
 * NAME: GREYSON KNIPPEL
 * ASSIGN: HW-8
 * COURSE: CPSC 321, Fall 2026
 * DESC: queries 6-11 on the cpsc321_db movie rental database
 *       (aggregates, GROUP BY, HAVING)
 *============================================================*/


-- question 6: total number of films, their min, max, and average
-- length, and the number of distinct special_features combinations
-- (each distinct stored special_features value counts as one)
SELECT COUNT(*) AS num_films,
       MIN(length) AS min_length,
       MAX(length) AS max_length,
       ROUND(AVG(length), 2) AS avg_length,
       COUNT(DISTINCT special_features) AS special_features
FROM film;

-- question 7: number of films and average length for each rating,
-- sorted from highest to lowest average length
SELECT rating, COUNT(*) AS num_films,
       ROUND(AVG(length), 2) AS avg_length
FROM film
GROUP BY rating
ORDER BY AVG(length) DESC;

-- question 8: for each category, the number of films and the min, max,
-- and average rental rate and replacement cost, sorted by category name
SELECT c.name, COUNT(*) AS num_films,
       MIN(f.rental_rate) AS min_rate,
       MAX(f.rental_rate) AS max_rate,
       ROUND(AVG(f.rental_rate), 2) AS avg_rate,
       MIN(f.replacement_cost) AS min_cost,
       MAX(f.replacement_cost) AS max_cost,
       ROUND(AVG(f.replacement_cost), 2) AS avg_cost
FROM category AS c
    JOIN film_category AS fc ON c.category_id = fc.category_id
    JOIN film AS f ON fc.film_id = f.film_id
GROUP BY c.category_id
ORDER BY c.name;

-- question 9: number of rentals of 'classics' films for each store and
-- rating, using the store of the rented copy
-- sorted by store id, then most to fewest rentals, then rating
SELECT i.store_id, f.rating, COUNT(*) AS num_rentals
FROM rental AS r
    JOIN inventory AS i ON r.inventory_id = i.inventory_id
    JOIN film AS f ON i.film_id = f.film_id
    JOIN film_category AS fc ON f.film_id = fc.film_id
    JOIN category AS c ON fc.category_id = c.category_id
WHERE c.name = 'Classics'
GROUP BY i.store_id, f.rating
ORDER BY i.store_id, num_rentals DESC, f.rating;

-- question 10: PG-rated horror films rented at least 10 times,
-- sorted from most to fewest rentals (ties may be in any order)
-- (grouped by film_id, the primary key, so f.title may be selected)
SELECT f.title, COUNT(*) AS num_rentals
FROM rental AS r
    JOIN inventory AS i ON r.inventory_id = i.inventory_id
    JOIN film AS f ON i.film_id = f.film_id
    JOIN film_category AS fc ON f.film_id = fc.film_id
    JOIN category AS c ON fc.category_id = c.category_id
WHERE f.rating = 'PG'
    AND c.name = 'Horror'
GROUP BY f.film_id
HAVING COUNT(*) >= 10
ORDER BY num_rentals DESC;

-- question 11: actors in at least 5 sports films, sorted from most to
-- fewest films, then last name, then first name
-- (film is not joined: film_actor and film_category share film_id)
SELECT a.first_name, a.last_name, COUNT(*) AS num_sports_films
FROM actor AS a
    JOIN film_actor AS fa ON a.actor_id = fa.actor_id
    JOIN film_category AS fc ON fa.film_id = fc.film_id
    JOIN category AS c ON fc.category_id = c.category_id
WHERE c.name = 'Sports'
GROUP BY a.actor_id
HAVING COUNT(*) >= 5
ORDER BY num_sports_films DESC, a.last_name, a.first_name;
