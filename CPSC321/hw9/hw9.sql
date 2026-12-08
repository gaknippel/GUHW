/*============================================================
 * NAME: GREYSON KNIPPEL
 * ASSIGN: HW9
 * COURSE: CPSC 321, Fall 2026
 * DESC: queries 1-6 on the cpsc321_db movie rental database
 *       (subqueries, CTEs, CASE)
 *============================================================*/


-- question 1: longest films (max length over all films) whose
-- replacement cost is above the average over all films
SELECT f.film_id, f.title, f.length, f.replacement_cost
FROM film AS f
WHERE f.length = (SELECT MAX(length) FROM film)
    AND f.replacement_cost > (SELECT AVG(replacement_cost) FROM film);

-- question 2: actors who have not acted in any G rated film,
-- sorted by actor id
SELECT a.actor_id, a.first_name, a.last_name
FROM actor AS a
WHERE NOT EXISTS (SELECT *
                  FROM film_actor AS fa
                      JOIN film AS f ON fa.film_id = f.film_id
                  WHERE fa.actor_id = a.actor_id
                      AND f.rating = 'G')
ORDER BY a.actor_id;

-- question 3: category (or categories if tied) with the most G rated
-- films that are at least 90 minutes long
SELECT c.name, COUNT(*) AS num_films
FROM category AS c
    JOIN film_category AS fc ON c.category_id = fc.category_id
    JOIN film AS f ON fc.film_id = f.film_id
WHERE f.rating = 'G'
    AND f.length >= 90
GROUP BY c.category_id
HAVING COUNT(*) >= ALL (SELECT COUNT(*)
                        FROM film_category AS fc2
                            JOIN film AS f2 ON fc2.film_id = f2.film_id
                        WHERE f2.rating = 'G'
                            AND f2.length >= 90
                        GROUP BY fc2.category_id);

-- question 4: PG films rented more than the average PG film (average
-- over PG films rented at least once), sorted from most to fewest rentals then by film id
SELECT f.film_id, f.title, COUNT(*) AS num_rentals
FROM film AS f
    JOIN inventory AS i ON f.film_id = i.film_id
    JOIN rental AS r ON i.inventory_id = r.inventory_id
WHERE f.rating = 'PG'
GROUP BY f.film_id
HAVING COUNT(*) > (SELECT AVG(pc.num_rentals)
                   FROM (SELECT COUNT(*) AS num_rentals
                         FROM film AS f2
                             JOIN inventory AS i2 ON f2.film_id = i2.film_id
                             JOIN rental AS r2 ON i2.inventory_id = r2.inventory_id
                         WHERE f2.rating = 'PG'
                         GROUP BY f2.film_id) AS pc)
ORDER BY num_rentals DESC, f.film_id;

-- question 5: films stocked at every store whose length is above the
-- average length of all films, sorted by film id
SELECT f.film_id, f.title
FROM film AS f
    JOIN inventory AS i ON f.film_id = i.film_id
WHERE f.length > (SELECT AVG(length) FROM film)
GROUP BY f.film_id
HAVING COUNT(DISTINCT i.store_id) = (SELECT COUNT(*) FROM store)
ORDER BY f.film_id;

-- question 6: classify each rented film as above, below, or at the
-- average rental count for its rating, sorted by rating then film id
WITH film_rental_counts AS (
    SELECT f.film_id, f.title, f.rating, COUNT(*) AS num_rentals
    FROM film AS f
        JOIN inventory AS i ON f.film_id = i.film_id
        JOIN rental AS r ON i.inventory_id = r.inventory_id
    GROUP BY f.film_id
),
rating_averages AS (
    SELECT rating, AVG(num_rentals) AS avg_rentals
    FROM film_rental_counts
    GROUP BY rating
)
SELECT frc.film_id, frc.title, frc.rating, frc.num_rentals,
       ROUND(ra.avg_rentals, 2) AS avg_rentals,
       CASE
           WHEN frc.num_rentals > ra.avg_rentals THEN 'above average'
           WHEN frc.num_rentals < ra.avg_rentals THEN 'below average'
           ELSE 'average'
       END AS classification
FROM film_rental_counts AS frc
    JOIN rating_averages AS ra ON frc.rating = ra.rating
ORDER BY frc.rating, frc.film_id;
