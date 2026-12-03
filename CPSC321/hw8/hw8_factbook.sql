/*============================================================
 * NAME: GREYSON KNIPPEL
 * ASSIGN: HW-8
 * COURSE: CPSC 321, Fall 2026
 * DESC: factbook tables from hw5, recreated and populated,
 *       then queries 1-5 (aggregates)
 *       note: the gdp column stores gdp per capita
 *============================================================*/


-- hw4 cleanup: objects that depend on the tables below
DROP VIEW IF EXISTS border_full;
DROP FUNCTION IF EXISTS large_cities;
DROP PROCEDURE IF EXISTS add_province;
DEALLOCATE ALL;


DROP TABLE IF EXISTS border;
DROP TABLE IF EXISTS city;
DROP TABLE IF EXISTS province;
DROP TABLE IF EXISTS country;
-- country: each country's code, name, gdp per capita, and inflation
CREATE TABLE country (
    country_code CHAR(2) NOT NULL,
    country_name VARCHAR(60) NOT NULL,
    gdp INT NOT NULL,
    inflation NUMERIC(5, 1) NOT NULL,
    PRIMARY KEY (country_code)
);
-- province: a province within a country and its area in km^2
CREATE TABLE province (
    province_name VARCHAR(30) NOT NULL,
    country_code CHAR(2) NOT NULL,
    area INT NOT NULL,
    PRIMARY KEY (province_name, country_code),
    FOREIGN KEY (country_code) REFERENCES country (country_code)
);
-- city: a city within a province and its total population
CREATE TABLE city (
    city_name VARCHAR(40) NOT NULL,
    province_name VARCHAR(30) NOT NULL,
    country_code CHAR(2) NOT NULL,
    population INT NOT NULL,
    PRIMARY KEY (city_name, province_name, country_code),
    FOREIGN KEY (province_name, country_code)
        REFERENCES province (province_name, country_code)
);
-- border: a shared border between two different countries and its
-- length in km
CREATE TABLE border (
    country_code_1 CHAR(2) NOT NULL,
    country_code_2 CHAR(2) NOT NULL,
    border_length INT NOT NULL,
    PRIMARY KEY (country_code_1, country_code_2),
    FOREIGN KEY (country_code_1) REFERENCES country (country_code),
    FOREIGN KEY (country_code_2) REFERENCES country (country_code),
    CHECK (country_code_1 <> country_code_2)
);


INSERT INTO country VALUES
    ('US', 'United States of America', 46900, 3.8),
    ('CA', 'Canada', 43100, 2.4),
    ('MX', 'Mexico', 15300, 4.7),
    ('DE', 'Germany', 52100, 2.2),
    ('IS', 'Iceland', 52100, 3.1),      -- no provinces or cities
    ('BE', 'Belgium', 48700, 2.9),
    ('NL', 'Netherlands', 57000, 3.3),
    ('PE', 'Peru', 7100, 2.0);          -- hw8: fails q5 gdp condition
INSERT INTO province VALUES
    ('Washington', 'US', 184661),
    ('Oregon', 'US', 254799),
    ('Ontario', 'CA', 1076395),
    ('British Columbia', 'CA', 944735),
    ('Jalisco', 'MX', 78599),
    ('Sonora', 'MX', 179355),
    ('Bavaria', 'DE', 70550),
    ('Saxony', 'DE', 18450),
    ('Limburg', 'BE', 2422),
    ('Limburg', 'NL', 2210),
    ('Cusco', 'PE', 71987);
INSERT INTO city VALUES
    ('Seattle', 'Washington', 'US', 737015),
    ('Spokane', 'Washington', 'US', 228989),
    ('Vancouver', 'Washington', 'US', 190915),
    ('Portland', 'Oregon', 'US', 652503),
    ('Salem', 'Oregon', 'US', 175535),
    ('Eugene', 'Oregon', 'US', 176654),
    ('Toronto', 'Ontario', 'CA', 2794356),
    ('Ottawa', 'Ontario', 'CA', 1017449),
    ('Portland', 'Ontario', 'CA', 15000),
    ('Vancouver', 'British Columbia', 'CA', 662248),
    ('Victoria', 'British Columbia', 'CA', 91867),
    ('Kelowna', 'British Columbia', 'CA', 144576),
    ('Guadalajara', 'Jalisco', 'MX', 1385629),
    ('Zapopan', 'Jalisco', 'MX', 1476491),
    ('Tlaquepaque', 'Jalisco', 'MX', 687127),
    ('Hermosillo', 'Sonora', 'MX', 936263),
    ('Ciudad Obregon', 'Sonora', 'MX', 436484),
    ('Nogales', 'Sonora', 'MX', 264782),
    ('Munich', 'Bavaria', 'DE', 1512491),
    ('Nuremberg', 'Bavaria', 'DE', 523026),
    ('Neustadt', 'Bavaria', 'DE', 13000),
    ('Dresden', 'Saxony', 'DE', 563311),
    ('Leipzig', 'Saxony', 'DE', 616093),
    ('Neustadt', 'Saxony', 'DE', 12000),
    ('Hasselt', 'Limburg', 'BE', 80000),
    ('Genk', 'Limburg', 'BE', 100000),
    ('Tongeren', 'Limburg', 'BE', 30000),   
    ('Maastricht', 'Limburg', 'NL', 120000),
    ('Venlo', 'Limburg', 'NL', 100000),
    ('Sittard', 'Limburg', 'NL', 100000),
    ('Cusco', 'Cusco', 'PE', 428450),
    ('Sicuani', 'Cusco', 'PE', 60000);
INSERT INTO border VALUES
    ('MX', 'US', 3145),
    ('US', 'CA', 8891),
    ('CA', 'MX', 500),
    ('BE', 'NL', 450),
    ('DE', 'NL', 577);


-- question 1: average and total population of cities in provinces
-- with area >= 100000 km^2 and in countries with inflation <= 4.0
-- (qualifying: all US and CA cities; Sonora (MX) is cut by inflation
--  Bavaria (DE) is cut by area)
SELECT ROUND(AVG(ci.population), 2) AS avg_population,
       SUM(ci.population) AS total_population
FROM city AS ci
    JOIN province AS p ON ci.province_name = p.province_name
                      AND ci.country_code = p.country_code
    JOIN country AS co ON ci.country_code = co.country_code
WHERE p.area >= 100000
    AND co.inflation <= 4.0;

-- question 2: total area of each country (sum of its province areas)
-- province already has country_code, so no join is needed
-- (iceland has no provinces, so it has no total area and is not listed)
SELECT country_code, SUM(area) AS total_area
FROM province
GROUP BY country_code;

-- question 3: gdp per capita, inflation, and total city population of
-- each country. the gdp column already stores gdp per capita
-- left join keeps countries with no cities like iceland
-- their total population is NULL
SELECT co.country_code, co.country_name, co.gdp AS gdp_per_capita,
       co.inflation, SUM(ci.population) AS total_population
FROM country AS co
    LEFT JOIN city AS ci ON co.country_code = ci.country_code
GROUP BY co.country_code;

-- question 4: countries ordered by number of cities, most to fewest,
-- ties broken by country code 
-- left join keeps iceland with 0 cities, COUNT(ci.city_name) is used
-- instead of COUNT(*) NULL row from the left join counts as 0
SELECT co.country_code, co.country_name,
       COUNT(ci.city_name) AS num_cities
FROM country AS co
    LEFT JOIN city AS ci ON co.country_code = ci.country_code
GROUP BY co.country_code
ORDER BY num_cities DESC, co.country_code;

-- question 5: countries with total city population < 1000000 and
-- gdp per capita > 40000, sorted fewest to most cities, then highest
-- to lowest gdp per capita, then country code
-- (qualifying: BE and NL, both 3 cities PE is cut by gdp;
--  US, CA, and DE pass gdp but are cut by total population)
-- gdp is checked in WHERE (one row at a time), the population total is
-- checked in HAVING (needs SUM, so it runs after grouping)
SELECT co.country_code, co.gdp AS gdp_per_capita,
       SUM(ci.population) AS total_population,
       COUNT(ci.city_name) AS num_cities
FROM country AS co
    JOIN city AS ci ON co.country_code = ci.country_code
WHERE co.gdp > 40000
GROUP BY co.country_code
HAVING SUM(ci.population) < 1000000
ORDER BY num_cities, gdp_per_capita DESC, co.country_code;
