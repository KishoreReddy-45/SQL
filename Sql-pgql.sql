-- Drop existing tables if already present
DROP TABLE IF EXISTS df;
DROP TABLE IF EXISTS df1;
DROP TABLE IF EXISTS cust;
DROP TABLE IF EXISTS prod;

-- Create table df
CREATE TABLE df (
    id INT,
    tdate VARCHAR(20),
    amount NUMERIC,
    category VARCHAR(50),
    product VARCHAR(50),
    spendby VARCHAR(20)
);

-- Create table df1
CREATE TABLE df1 (
    id INT,
    tdate VARCHAR(20),
    amount NUMERIC,
    category VARCHAR(50),
    product VARCHAR(50),
    spendby VARCHAR(20)
);

-- Create table cust
CREATE TABLE cust (
    id INT,
    name VARCHAR(50)
);

-- Create table prod
CREATE TABLE prod (
    id INT,
    product VARCHAR(50)
);

-- Insert sample data into df
INSERT INTO df VALUES
(0, '06-26-2011', 300.4, 'Exercise', 'GymnasticsPro', 'cash'),
(1, '05-26-2011', 200.0, 'Exercise Band', 'Weightlifting', 'credit'),
(2, '06-01-2011', 300.4, 'Exercise', 'Gymnastics Pro', 'cash'),
(3, '06-05-2011', 100.0, 'Gymnastics', 'Rings', 'credit'),
(4, '12-17-2011', 300.0, 'Team Sports', 'Field', 'cash'),
(5, '02-14-2011', 200.0, 'Gymnastics', NULL, 'cash'),
(6, '06-05-2011', 100.0, 'Exercise', 'Rings', 'credit'),
(7, '12-17-2011', 300.0, 'Team Sports', 'Field', 'cash'),
(8, '02-14-2011', 200.0, 'Gymnastics', NULL, 'cash');

-- Insert sample data into df1
INSERT INTO df1 VALUES
(4, '12-17-2011', 300.0, 'Team Sports', 'Field', 'cash'),
(5, '02-14-2011', 200.0, 'Gymnastics', NULL, 'cash'),
(6, '02-14-2011', 200.0, 'Winter', NULL, 'cash'),
(7, '02-14-2011', 200.0, 'Winter', NULL, 'cash');

-- Insert sample data into cust
INSERT INTO cust VALUES
(1, 'raj'),
(2, 'ravi'),
(3, 'sai'),
(5, 'rani');

-- Insert sample data into prod
INSERT INTO prod VALUES
(1, 'mouse'),
(3, 'mobile'),
(7, 'laptop');

-- ========================================
-- QUERIES FROM SPARK SQL CONVERTED TO POSTGRESQL
-- ========================================

-- 1. Order by id
SELECT * FROM df ORDER BY id;
SELECT * FROM df1 ORDER BY id;

-- 2. Validate data
SELECT * FROM df;

-- 3. Select 2 columns
SELECT id, tdate FROM df ORDER BY id;

-- 4. Filter category = 'Exercise'
SELECT id, tdate, category FROM df WHERE category = 'Exercise' ORDER BY id;

-- 5. Multi-column filter
SELECT id, tdate, category, spendby
FROM df
WHERE category = 'Exercise' AND spendby = 'cash';

-- 6. Multi-value filter
SELECT * FROM df
WHERE category IN ('Exercise', 'Gymnastics');

-- 7. Like filter
SELECT * FROM df
WHERE product LIKE '%Gymnastics%';

-- 8. Not filter
SELECT * FROM df
WHERE category <> 'Exercise';

-- 9. Not in filter
SELECT * FROM df
WHERE category NOT IN ('Exercise', 'Gymnastics');

-- 10. Null filter
SELECT * FROM df
WHERE product IS NULL;

-- 11. Not null filter
SELECT * FROM df
WHERE product IS NOT NULL;

-- 12. Max, Min, Count
SELECT MAX(id) FROM df;
SELECT MIN(id) FROM df;
SELECT COUNT(1) FROM df;

-- 13. Case statement
SELECT *,
       CASE WHEN spendby = 'cash' THEN 1 ELSE 0 END AS status
FROM df;

-- 14. Concat & concat_ws
SELECT CONCAT(id, '-', category) AS concat
FROM df;

SELECT CONCAT_WS('-', id, category, product) AS concat
FROM df;

-- 15. Lower case
SELECT category, LOWER(category) AS lower
FROM df;

-- 16. Ceil / Round
SELECT amount, CEIL(amount) FROM df;
SELECT amount, ROUND(amount) FROM df;

-- 17. Replace nulls
SELECT COALESCE(product, 'NA') FROM df;

-- 18. Trim
SELECT TRIM(product) FROM df;

-- 19. Distinct
SELECT DISTINCT category, spendby FROM df;

-- 20. Substring with trim
SELECT SUBSTRING(TRIM(product) FROM 1 FOR 10)
FROM df;

-- 21. Split operation (substring_index)
SELECT split_part(category, ' ', 1) AS spl
FROM df;

-- 22. Union all / Union
SELECT * FROM df
UNION ALL
SELECT * FROM df1;

SELECT * FROM df
UNION
SELECT * FROM df1
ORDER BY id;

-- 23. Aggregations
SELECT category, SUM(amount) AS total
FROM df
GROUP BY category;

SELECT category, spendby, SUM(amount) AS total
FROM df
GROUP BY category, spendby;

SELECT category, spendby, SUM(amount) AS total, COUNT(amount) AS cnt
FROM df
GROUP BY category, spendby;

SELECT category, MAX(amount) AS max
FROM df
GROUP BY category;

SELECT category, MAX(amount) AS max
FROM df
GROUP BY category
ORDER BY category;

SELECT category, MAX(amount) AS max
FROM df
GROUP BY category
ORDER BY category DESC;

-- 24. Window functions
SELECT category, amount,
       ROW_NUMBER() OVER (PARTITION BY category ORDER BY amount DESC) AS row_number
FROM df;

SELECT category, amount,
       DENSE_RANK() OVER (PARTITION BY category ORDER BY amount DESC) AS dense_rank
FROM df;

SELECT category, amount,
       RANK() OVER (PARTITION BY category ORDER BY amount DESC) AS rank
FROM df;

SELECT category, amount,
       LEAD(amount) OVER (PARTITION BY category ORDER BY amount DESC) AS lead
FROM df;

SELECT category, amount,
       LAG(amount) OVER (PARTITION BY category ORDER BY amount DESC) AS lag
FROM df;

-- 25. Having clause
SELECT category, COUNT(category) AS cnt
FROM df
GROUP BY category
HAVING COUNT(category) > 1;

-- 26. Joins
-- Inner Join
SELECT a.id, a.name, b.product
FROM cust a
JOIN prod b ON a.id = b.id;

-- Left Join
SELECT a.id, a.name, b.product
FROM cust a
LEFT JOIN prod b ON a.id = b.id;

-- Right Join
SELECT a.id, a.name, b.product
FROM cust a
RIGHT JOIN prod b ON a.id = b.id;

-- Full Join
SELECT a.id, a.name, b.product
FROM cust a
FULL JOIN prod b ON a.id = b.id;

-- Left Anti Join
SELECT a.id, a.name
FROM cust a
WHERE NOT EXISTS (SELECT 1 FROM prod b WHERE a.id = b.id);

-- Left Semi Join
SELECT a.id, a.name
FROM cust a
WHERE EXISTS (SELECT 1 FROM prod b WHERE a.id = b.id);

-- 27. Date format conversion
SELECT id,
       tdate,
       TO_CHAR(TO_DATE(tdate, 'MM-DD-YYYY'), 'YYYY-MM-DD') AS con_date
FROM df;

-- 28. Subquery example
SELECT SUM(amount) AS total, con_date
FROM (
    SELECT id,
           tdate,
           TO_CHAR(TO_DATE(tdate, 'MM-DD-YYYY'), 'YYYY-MM-DD') AS con_date,
           amount, category, product, spendby
    FROM df
) sub
GROUP BY con_date;
