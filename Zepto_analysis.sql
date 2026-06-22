drop table  if exists zepto;
create table zepto(
--creating sku_id for each row which act as a primary key
sku_id Serial primary key,
--category column 
Category varchar(120),
--name column 
name varchar(120) not null,
--mrp column
mrp numeric(8,2),
--discount percent column
discountPercent numeric(5,2),
--available quantity column which is integer
availableQuantity integer,
--discounted selling price
discountedSellingPrice numeric(8,2),
--weight in gms
weightInGms integer,
--out of stock 
outOfStock boolean,
--quantity
quantity integer

);
--Copying all data from CSV file
COPY zepto(
    Category,
    name,
    mrp,
    discountPercent,
    availableQuantity,
    discountedSellingPrice,
    weightInGms,
    outOfStock,
    quantity
)
FROM 'D:\Desktop\documents\Data and Business Analyst\SQL Project for Data Analysis\archive\zepto_v2.csv'
DELIMITER ','
CSV HEADER;
-- Baisc Queries
Select Count(*) from zepto;
--Selecting all null values  or checking if there are null values
Select * from zepto where 
name is null or Category is null or 
mrp is null or 
discountPercent is null or
availableQuantity is null or
discountedSellingPrice is null or
weightInGms is null or
outOfStock is null or 
quantity is null;

--Explore all different product categories in the data
select distinct Category from Zepto order by Category;

--How many are in stock and how many are out of stock
select Count(sku_id),outOfStock from zepto group by outofStock;

--Product names present multiple times
select name,count(sku_id) as "countind" from zepto group by name having count(sku_id)>1 order by count(sku_id) desc ;

--Data cleaning
--1. Checking if there are any where products price is 0

select * from zepto  where mrp=0 or discountedSellingPrice=0 ;

--2. deleting all rows where mrp is 0
Delete from zepto where mrp=0;

--convert paise to rupee
update zepto set mrp=mrp/100.0,discountedSellingPrice= discountedSellingPrice/100.0;

Select mrp from zepto;

--Business Insights

-- find the top 10 best value products based on discount percentage.

select distinct discountPercent, name,mrp from zepto order by discountPercent desc limit 10 ;

--what are the products with high mrp but out of stock

select distinct name ,mrp,outOfStock from zepto where outOfStock = true and mrp>300 order by mrp desc ;

--calculate estimated revenue for each category

select distinct category,sum(discountedSellingPrice*availableQuantity) from zepto group by category order by sum(discountedSellingPrice*availableQuantity);

--Find all products where mrp>500 and discount <100

select distinct name ,mrp,discountedSellingPrice, mrp-discountedSellingPrice as "discount" from zepto where mrp>500 and mrp-discountedSellingPrice<100 order by discount desc;

--Identify top 5 categories offering highest average discount percentage?

select distinct category,avg(discountPercent)  as "avgdis" from zepto  group  by category order by avg(discountPercent) desc limit 5;

--Find price per gram for products above 100g and sort by best value?

select distinct discountedSellingPrice/weightIngms as "ppg" from zepto where weightInGms !=0 order by discountedSellingPrice/weightIngms desc;

--Group the products into categories like bulk,low,medium

select name ,quantity,category, case 
                                   when quantity = 0 Then 'low' 
								   when quantity <=(select avg(quantity) from zepto) then 'medium'
								  else 'high' end as stock_level
from zepto order by stock_level;
--What is the total inventory weight per category?
select category,sum(weightInGms+availableQuantity) as "totalinventoryweight" from zepto group by category order by totalinventoryweight desc;