CREATE DATABASE retail_sales_db;
USE retail_sales_db;

CREATE TABLE retail_sales (
    transactions_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(10),
    age INT,
    category VARCHAR(50),
    quantiy INT,
    price_per_unit FLOAT,
    cogs FLOAT,
    total_sale FLOAT
);
LOAD DATA INFILE "C:\Users\Admin\Downloads\SQL - Retail Sales Analysis_utf .csv"
INTO TABLE retail_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT * FROM retail_sales LIMIT 10;
select count(*) from retail_sales;

-- Data cleaning
select * from retail_sales
where transactions_id is null;

select * from retail_sales
where sale_date is null;

select * from retail_sales
where sale_time is null;

select * from retail_sales
where customer_id is null;

select * from retail_sales
where gender is null;

select * from retail_sales
where age is null;

select * from retail_sales
where category is null;

select * from retail_sales
where quantiy is null;

select * from retail_sales
where price_per_unit is null
	or
    cogs is null 
    or
    total_sale is null ;
SET SQL_SAFE_UPDATES = 0;

DELETE FROM retail_sales
WHERE 
    transactions_id IS NULL OR
    sale_date IS NULL OR
    sale_time IS NULL OR
    customer_id IS NULL OR
    gender IS NULL OR
    age IS NULL OR
    category IS NULL OR
    quantiy IS NULL OR
    price_per_unit IS NULL OR
    cogs IS NULL OR
    total_sale IS NULL;

SET SQL_SAFE_UPDATES = 1;
select count(*) from retail_sales;

-- data exploration 
-- how many sales we have ?
select count(*) as total_sales from retail_sales;

-- how many customers we have ?
select count(*) as total_sales from retail_sales;

-- how many unique customers we have ?
select count(distinct customer_id) from retail_sales;

-- how many unique category we have ?
select distinct category from retail_sales ;

-- data analysis and buisness key problems 
-- Q.1 Retrieve all columns for sales made on '2022-11-05'

SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';



-- Q.2 Retrieve all transactions where category is 'Clothing'
-- and quantity sold is more than 10 in Nov-2022

SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantiy > 10
  AND sale_date BETWEEN '2022-11-01' AND '2022-11-30';



-- Q.3 Calculate total sales for each category

SELECT category,
       SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY category;



-- Q.4 Find average age of customers who purchased from 'Beauty' category

SELECT AVG(age) AS average_age
FROM retail_sales
WHERE category = 'Beauty';



-- Q.5 Find all transactions where total_sale is greater than 1000

SELECT *
FROM retail_sales
WHERE total_sale > 1000;



-- Q.6 Find total number of transactions made by each gender in each category

SELECT gender,
       category,
       COUNT(transactions_id) AS total_transactions
FROM retail_sales
GROUP BY gender, category;



-- Q.7 Calculate average sale for each month
-- and find best selling month in each year

SELECT year,
       month,
       avg_sale
FROM
(
    SELECT 
        EXTRACT(YEAR FROM sale_date) AS year,
        EXTRACT(MONTH FROM sale_date) AS month,
        AVG(total_sale) AS avg_sale,
        
        RANK() OVER(
            PARTITION BY EXTRACT(YEAR FROM sale_date)
            ORDER BY AVG(total_sale) DESC
        ) AS rank_no
        
    FROM retail_sales
    GROUP BY 
        EXTRACT(YEAR FROM sale_date),
        EXTRACT(MONTH FROM sale_date)
) AS t
WHERE rank_no = 1;



-- Q.8 Find top 5 customers based on highest total sales

SELECT customer_id,
       SUM(total_sale) AS highest_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY highest_sales DESC
LIMIT 5;



-- Q.9 Find number of unique customers who purchased from each category

SELECT category,
       COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category;



-- Q.10 Create each shift and number of orders
-- Morning <=12
-- Afternoon BETWEEN 12 AND 17
-- Evening >17

SELECT 
    CASE
        WHEN EXTRACT(HOUR FROM sale_time) <= 12 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 13 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS shift,
    
    COUNT(transactions_id) AS number_of_orders
    
FROM retail_sales
GROUP BY shift;