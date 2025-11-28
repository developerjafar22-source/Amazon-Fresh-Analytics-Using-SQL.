/*Task 1: Create an ER diagram
  Task 2: Identify the primary keys and foreign keys*/
create database amazon_store;
create table amazon_store.customers 
(Customer_ID int primary key,Name varchar(50),Position varchar(50));

create table amazon_store.Orders 
(OrderID int primary key,Customer_ID int,OrderDate date,foreign key (Customer_ID) references customers(Customer_ID));

create table amazon_store.products 
(ProductID int primary key,Customer_ID int,OrderID int,OrderDate date,foreign key (Customer_ID)
 references customers(Customer_ID),foreign key (OrderID) references Orders(OrderID));

/*  Task 3:Retrieve all customers from a specific city, Fetch all products under the "Fruits" category.*/
use amazon;

select *from amazon.customers;

select * from amazon.customers 
where city = "North Kyle";

select * from amazon.products
 where Category = "Fruits";

/*Task 4: Write DDL statements
o CustomerID as the primary key.
o Ensure Age cannot be null and must be greater than 18.
o Add a unique constraint for Name.*/

create table amazon.Customers_2 
(CustomerID int primary key,Name varchar(100) unique,Age int not null,constraint chk_age_customers_2 check (Age > 18));
select*from amazon.Customers_2;
/*Task 5: Insert 3 new rows into the Products table using INSERT statements.*/

insert into amazon.products (ProductID, ProductName, Category,subCategory,PricePerUnit,StockQuantity,SupplierID)
values ('f47ac10b-58cc-4372-a567-0e01b2c3d479', 'Rumman', 'Fruits','sub-fruit-2',50, 70,'a3f5b672-1c7e-4f23-8d92-3c7e9a4ejafa'),
('9b2f7d89-8f12-4a1a-b24c-62d9d5f56c21', 'Zaithoon','Oil', 'sub-oil-6',60, 80,'b9d2f4a1-6e48-44e7-a8b1-0f6c3d27afar'),
('3c9a0d57-4c86-4c37-8b01-7d45f0b981af', 'Theen Fruit','Fruit','sub-fruits-0',70, 90,'d7c10b2e-3f94-43b0-95f4-6a1e8c74fara');
select * from amazon.products;

/*Task 6: Update the stock quantity of a product where ProductID matches a specific ID.*/

update amazon.products set StockQuantity = "200"
where ProductID = '2aa28375-c563-41b5-aa33-8e2c2e0f4db9';

/*Task 7: Delete a supplier from the Suppliers table where their city matches a specific value.*/
select * from amazon.suppliers;
delete from Suppliers 
where City = 'New James';

/*Task 8: Use SQL constraints to:
o Add a CHECK constraint to ensure that ratings in the Reviews table are between
1 and 5.
o Add a DEFAULT constraint for the PrimeMember column in the Customers table
(default value: "No").*/

alter table amazon.reviews 
add constraint chk_rating check (rating between 1 and 5);

alter table amazon.customers 
modify column PrimeMember varchar(3) not null default 'No';

/*Task 9: Write queries using:
o WHERE clause to find orders placed after 2024-01-01.
o HAVING clause to list products with average ratings greater than 4.
o GROUP BY and ORDER BY clauses to rank products by total sales.*/

select *from Orders where OrderDate > '2024-01-01';

select ProductID, avg(Rating) as AverageRating from amazon.reviews 
group by ProductID having avg(Rating) > 4;

select ProductID, SUM(Quantity) as TotalSales from amazon.order_details 
group by ProductID order by TotalSales desc;

/*Task 10: Identifying High-Value Customers
Scenario:
Amazon Fresh wants to identify top customers based on their total spending. We will:
1. Calculate each customer's total spending.
2. Rank customers based on their spending.
3. Identify customers who have spent more than ₹5,000.*/

select CustomerID, SUM(OrderAmount) as TotalSpending from amazon.orders 
group by CustomerID;

select Orders.CustomerID,Customers.Name,SUM(order_details.Quantity * order_details.UnitPrice) AS TotalSpending from amazon.orders 
join order_details on Orders.OrderID = order_details.OrderID 
join Customers on Orders.CustomerID = Customers.CustomerID 
group by Orders.CustomerID, Customers.Name 
order by TotalSpending desc;

select CustomerID,SUM(OrderAmount) as TotalSpending from amazon.orders 
group by CustomerID having SUM(OrderAmount) > 5000;
/*
Task 11: Use SQL to:
o Join the Orders and OrderDetails tables to calculate total revenue per order.
o Identify customers who placed the most orders in a specific time period.
o Find the supplier with the most products in stock.*/
select Orders.OrderID,SUM(order_details.Quantity * order_details.UnitPrice) as TotalRevenue from amazon.orders 
join order_details on Orders.OrderID = order_details.OrderID 
group by Orders.OrderID;

select CustomerID,COUNT(OrderID) as OrderCount from amazon.orders 
where OrderDate between '2024-01-01' and '2024-12-31'
group by CustomerID 
order by OrderCount desc limit 1;

select SupplierID,SUM(PricePerUnit) as TotalStock from amazon.products 
group by SupplierID 
order by TotalStock desc limit 1;

select * from amazon.products;

/*
Task 12: Normalize the Products table to 3NF:
o Separate product categories and subcategories into a new table.
o Create foreign keys to maintain relationships.*/

create table Cat_table
(CategoryID int auto_increment primary key,Category varchar(100) not null,SubCategory varchar(100) not null,unique (Category, SubCategory));

insert into Cat_table (Category, SubCategory) 
select distinct Category, SubCategory from amazon.products;

alter table amazon.products 
add column CategoryID Int;

update amazon.products 
join Cat_table on Products.Category = Cat_table.Category and Products.SubCategory = Cat_table.SubCategory set Products.CategoryID = Cat_table.CategoryID;

alter table amazon.products 
drop foreign key fk_category;

alter table amazon.products 
add constraint fk_category foreign key (CategoryID) 
references Cat_table(CategoryID);


/*
Task 13: Write a subquery to:
o Identify the top 3 products based on sales revenue.
o Find customers who haven’t placed any orders yet.*/
SELECT products.ProductID, products.ProductName, SUM(order_details.Quantity * order_details.UnitPrice) as TotalRevenue FROM amazon.products products 
join order_details on products.ProductID = order_details.ProductID 
group by products.ProductID, products.ProductName 
order by TotalRevenue desc limit 3;

select CustomerID, Name from amazon.customers 
where not exists (select 1 from Orders where Orders.CustomerID = Customers.CustomerID);

/*
Task 14: Provide actionable insights:
o Which cities have the highest concentration of Prime members?
o What are the top 3 most frequently ordered categories*/

select City, COUNT(*) as PrimeMemberCount from amazon.customers 
where PrimeMember = 'Yes' 
group by City 
order by PrimeMemberCount desc;

select Products.Category, COUNT(*) as OrderCount from amazon.order_details 
join Products on order_details.ProductID = Products.ProductID 
group by Products.Category 
order by OrderCount desc limit 3;
















