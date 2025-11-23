--Запрос 1. Вывести все уникальные бренды, у которых есть хотя бы один продукт со стандартной стоимостью выше 1500 долларов, и который был продан как минимум 1000 раз (суммарное количество)

WITH products AS 
(SELECT oi.product_id, sum (quantity) 
FROM order_items oi 
LEFT JOIN product p ON oi.product_id = p.product_id 
GROUP BY oi.product_id
HAVING sum (quantity)  > 1000)
SELECT DISTINCT brand FROM product
WHERE standard_cost > 1500 AND product_id IN (SELECT product_id FROM products)

--Запрос 2. Для каждого дня в диапазоне с 2017-04-01 по 2017-04-09 включительно вывести количество подтвержденных онлайн-заказов и количество уникальных клиентов, совершивших эти заказы
SELECT count (order_id) AS approved_online_orders, count (DISTINCT customer_id) AS uniq_clients
FROM orders
WHERE order_date::DATE BETWEEN to_date('2017-04-01', 'YYYY-MM-DD') AND to_date('2017-04-09', 'YYYY-MM-DD') AND online_order IS TRUE AND order_status = 'Approved'

--Запрос 3. Вывести профессии для клиентов, которые: находятся в сфере 'IT' И их профессия начинается с Senior, находятся в сфере 'Financial Services' и их профессия начинается с Lead. 
--При этом для обоих пунктов учесть, что возраст клиентов должен быть старше 35 лет. Использовать UNION ALL для объединения 2 пунктов
WITH table1 AS (SELECT * FROM customer
WHERE job_industry_category = 'IT' AND job_title LIKE 'Senior%' AND (EXTRACT(YEAR FROM NOW()) - EXTRACT(YEAR FROM to_date("DOB", 'YYYY-MM-DD'))) > 35
UNION ALL 
SELECT * FROM customer
WHERE job_industry_category = 'Financial Services' AND job_title LIKE 'Lead%' AND (EXTRACT(YEAR FROM NOW()) - EXTRACT(YEAR FROM to_date("DOB", 'YYYY-MM-DD'))) > 35)
SELECT DISTINCT job_title FROM table1

-- Запрос 4. Вывести бренды, которые были куплены клиентами из сферы Financial Services, но НЕ были куплены клиентами из сферы IT
SELECT DISTINCT p.brand
FROM product p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
JOIN customer c ON o.customer_id = c.customer_id
WHERE c.job_industry_category = 'Financial Services'
  AND p.brand NOT IN (
        SELECT DISTINCT p2.brand
        FROM product p2
        JOIN order_items oi2 ON p2.product_id = oi2.product_id
        JOIN orders o2 ON oi2.order_id = o2.order_id
        JOIN customer c2 ON o2.customer_id = c2.customer_id
        WHERE c2.job_industry_category = 'IT'
  )

