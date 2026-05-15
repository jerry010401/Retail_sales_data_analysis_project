DROP DATABASE IF EXISTS Data_eda_analytics;
CREATE DATABASE Data_eda_analytics;
USE Data_eda_analytics;

CREATE TABLE dim_customers (
    customer_key INT,
    customer_id INT,
    customer_number VARCHAR(50),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    country VARCHAR(50),
    marital_status VARCHAR(50),
    gender VARCHAR(50),
    birthdate DATE,
    create_date DATE
);

CREATE TABLE dim_products (
    product_key INT,
    product_id INT,
    product_number VARCHAR(50),
    product_name VARCHAR(50),
    category_id VARCHAR(50),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    maintenance VARCHAR(50),
    cost INT,
    product_line VARCHAR(50),
    start_date DATE
);

CREATE TABLE fact_sales (
    order_number VARCHAR(50),
    product_key INT,
    customer_key INT,
    order_date DATE,
    shipping_date DATE,
    due_date DATE,
    sales_amount INT,
    quantity TINYINT,
    price INT
);

LOAD DATA LOCAL INFILE 'C:/Users/HP/Downloads/EDA_project/sql-data-analytics-project/datasets/flat-files/csv_files/dim_customers.csv'
INTO TABLE dim_customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/HP/Downloads/EDA_project/sql-data-analytics-project/datasets/flat-files/csv_files/dim_products.csv'
INTO TABLE dim_products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/HP/Downloads/EDA_project/sql-data-analytics-project/datasets/flat-files/csv_files/fact_sales.csv'
INTO TABLE fact_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;


select * from dim_customers
limit 5;

select * from dim_products
limit 5;

select * from fact_sales
limit 5;

-- Dimension and Measures
select distinct category 
from dim_products;    -- Category (Dimension)

 select sales_amount from fact_sales;  -- sales_amount (Measure)
 select distinct quantity from fact_sales; -- quantity (Measure)
show databases;
-- Database exploration
-- Explore all objects in the Database.
select * from information_schema.tables;

-- Explore all columns in the database.
select * from information_schema.columns;

-- Dimension Exploration 
-- Identify the unique values or categories in each dimensions. using DISTINCT keyword.
-- 1. Explore all countries our customers come from 
   select distinct country from dim_customers;  -- There are 6 countries customers came.


-- 2. Explore all categories 'Major Divisions'
select distinct category from dim_products; -- 4 category of products.
select distinct subcategory from dim_products; -- 36 sub category of products.
select count(product_id) from dim_products; --  total of 295 products

select category,subcategory,product_id
from dim_products
order by 1,2,3;

-- 3. Date Exploration
select 
min(start_date) as earliest_date,
timestampdiff(year,min(start_date),curdate()) as earliest_date_range_year,
max(start_date) as latest_date,
timestampdiff(year,max(start_date),curdate()) as latest_date_range_year
from dim_products; -- Identify the earliest and latest dates (bounderies)
-- understand the scope of the timespan. using TIMESTAMPDIFF function.
-- 3.1 Find the date of the first and last order.
select 
min(order_date) as first_order_date,
timestampdiff(year,min(order_date),curdate()) as first_orderDate_range_year,
max(order_date) as last_order_date,
timestampdiff(year,max(order_date),curdate()) as last_orderDate_range_year
from fact_sales;

-- 3.2 find the youngest and oldest customer
select 
min(birthdate) as oldest_customer,
timestampdiff(year,min(birthdate),curdate()) as oldest_customer_rangeyear, -- old customer age 109
max(birthdate)as youngest_customer,
timestampdiff(year,max(birthdate),curdate()) as youngest_customer_rangeyear -- youngest customer age 39
from dim_customers; 

-- 4. Measure Exploration
-- 4.1 find the total sales
select 
sum(sales_amount) as total_sales
from fact_sales;  -- total sales = 29356250

-- 4.2 find the average selling price
select 
avg(price) as avg_selling_price
from fact_sales;  -- average selling price = 486.0378

-- 4.3 find the total number of orders
select 
count(order_number) as total_orders 
from fact_sales;   -- total orders = 60398

select
count(distinct order_number) as total_orders
from fact_sales;  -- total orders = 27659

-- 4.4 find the total number of products
select 
count(product_key) as total_products 
from fact_sales;   -- total products = 60398

select 
count(distinct product_key) as total_products 
from fact_sales;   -- total products = 130

-- 4.5 find the total number of customers
select 
count(distinct customer_id) as total_customer
from dim_customers; -- total customer = 18484

-- 4.6 find how many items are solds
select 
sum(quantity) as item_solds
from fact_sales;  -- item solds = 60423

-- 4.7 find the total number of customers that has placed an orders.
select 
count(distinct customer_key) as placed_order_customers
from fact_sales; -- placed order customers = 18484

-- Generate the report for all key matrics of the business.
select 'Total Sales' as measure_name,round(sum(sales_amount),0) as measure_value 
from fact_sales
UNION ALL
select 'Total Quantity' as measure_name,round(sum(quantity),0) as measure_value
from fact_sales
UNION ALL
select 'Average Selling Price' as measure_name,round(avg(price),0) as measure_value
from fact_sales
UNION ALL 
select 'Total Number of Orders' as measure_name,round(count(distinct order_number),0) as measure_value
from fact_sales
UNION ALL
select 'Total Number of Products' as measure_name,round(count(product_key),0) as measure_value
from fact_sales
UNION ALL
select 'Total Number of customer' as measure_name,round(count(distinct customer_id),0) as measure_value
from dim_customers;

-- 5. Magnitude analysis
-- 5.1 Find the total number of customers by countries.
select country,
count(customer_key) as total_customers
from dim_customers
group by country
order by total_customers desc;
-- 5.2 Find the total number of customers by gender.
select 
gender,
count(customer_key) as total_customers
from dim_customers
group by gender
order by total_customers desc;
-- 5.3 Find the total products by categories. 
select 
category,
count(product_key) as total_products
from dim_products
group by category
order by total_products desc;
-- 5.4 What is the average costs in category.
select 
category,
avg(cost) as average_cost
-- round(count(cost),0) as average_cost
from dim_products
group by category
order by average_cost desc;
-- 5.5 what is the total revenue genarted for each category.
select 
c.category,
sum(f.sales_amount) as total_revenue
from fact_sales f 
left join dim_products c 
on c.product_key = f.product_key
group by c.category
order by total_revenue desc;

-- 5.6 what is the total revenue genarted for each customers.
select 
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from fact_sales f 
left join dim_customers c 
on c.customer_key = f.customer_key
group by c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc;

-- 5.7 what is distribution of sold items across countries.
select 
c.country,
sum(f.quantity)as sold_items
from fact_sales f 
left join dim_customers c 
on c.customer_key = f.customer_key
group by c.country
order by sold_items desc;

-- 6. Ranking Analysis
-- order the value of dimension by measure in the sense Top N performers or bottom N performers. 
-- 6.1 which 5 products generate the highest revenue.
select 
p.product_name,
sum(f.sales_amount) as total_revenue
from dim_products p 
left join fact_sales f 
on f.product_key = p.product_key 
group by p.product_name
order by total_revenue desc
limit 5;

-- Using Row_number window functions
select *
from (
	select 
p.product_name,
sum(f.sales_amount) as total_revenue,
row_number() over(order by sum(f.sales_amount)desc) as rank_products
from dim_products p 
left join fact_sales f 
on f.product_key = p.product_key
group by p.product_name)t
where rank_products <= 5; 

-- 6.2 What are 5 worst performing product in terms of sales. 
select 
p.product_name,
sum(f.sales_amount) as total_revenue
from dim_products p 
left join fact_sales f 
on f.product_key = p.product_key 
group by p.product_name
order by total_revenue;

-- Using row number window function
select *
from (
	select 
p.product_name,
sum(f.sales_amount) as total_revenue,
row_number() over(order by sum(f.sales_amount)) as rank_products
from dim_products p 
left join fact_sales f 
on f.product_key = p.product_key
group by p.product_name)t
where rank_products <= 5;

-- 6.3 find the top 10 customers who have generated the highest revenue and 3 customers with the fewest orders placed.
select 
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from dim_customers c 
left join fact_sales f 
on f.customer_key = c.customer_key
group by 
c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc 
limit 10;

-- Using row_number function
select * 
from (
select 
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue,
row_number() over (order by sum(f.sales_amount) desc) as rank_customer
from dim_customers c 
left join fact_sales f 
on f.customer_key = c.customer_key
group by 
c.customer_key,
c.first_name,
c.last_name)t
where rank_customer <=10;

-- 3 customer fewest order placed
select 
c.customer_key,
c.first_name,
c.last_name,
count(distinct order_number) as total_orders
from dim_customers c 
left join fact_sales f
on f.customer_key = c.customer_key
group by 
c.customer_key,
c.first_name,
c.last_name
order by total_orders 
limit 3;




