-- Experiment 3 : OLAP operations on GlobalGadgets Data Warehouse
-- VERSION FOR ONLINE COMPILERS (CodeChef SQL online compiler = SQLite 3.46) - tested there.
-- Complete on its own: Part A creates the tables and data, Part B has the OLAP queries.
-- Differences from the MySQL script: no CREATE DATABASE / USE; the roll-up uses UNION ALL for the grand-total row
-- (SQLite has no ROLLUP); LIMIT 1 is the same as in MySQL.
-- HOW TO USE: copy the whole file into the compiler and press Run.
-- The compiler prints the result of every SELECT one after another WITHOUT column names,
-- so a label like 'STEP 3: SLICE' is printed before each result to tell them apart.

-- ============================ PART A : SETUP ============================
PRAGMA foreign_keys = ON;
DROP TABLE IF EXISTS Fact_Sales;
DROP TABLE IF EXISTS Dim_Product;
DROP TABLE IF EXISTS Dim_Customer;
DROP TABLE IF EXISTS Dim_Time;
DROP TABLE IF EXISTS Dim_Location;

CREATE TABLE Dim_Product (
   Product_ID INT PRIMARY KEY,
   Product_Name VARCHAR(100),
   Category VARCHAR(50),
   Brand VARCHAR(50)
);

CREATE TABLE Dim_Customer (
   Customer_ID INT PRIMARY KEY,
   Customer_Name VARCHAR(100),
   Gender VARCHAR(10),
   Age INT
);

CREATE TABLE Dim_Time (
   Time_ID INT PRIMARY KEY,
   Date DATE,
   Month VARCHAR(20),
   Quarter VARCHAR(10),
   Year INT
);

CREATE TABLE Dim_Location (
   Location_ID INT PRIMARY KEY,
   City VARCHAR(50),
   State VARCHAR(50),
   Region VARCHAR(50)
);

-- Fact table
CREATE TABLE Fact_Sales (
  Sales_ID INT PRIMARY KEY,
  Product_ID INT,
  Customer_ID INT,
  Time_ID INT,
  Location_ID INT,
  Quantity INT,
  Sales_Amount DECIMAL(10,2),
  Discount DECIMAL(10,2),
  Profit DECIMAL(10,2),
  FOREIGN KEY(Product_ID) REFERENCES Dim_Product(Product_ID),
  FOREIGN KEY(Customer_ID) REFERENCES Dim_Customer(Customer_ID),
  FOREIGN KEY(Time_ID) REFERENCES Dim_Time(Time_ID),
  FOREIGN KEY(Location_ID) REFERENCES Dim_Location(Location_ID)
);

-- Insert records
INSERT INTO Dim_Product VALUES
(101,'Laptop','Electronics','Dell'),
(102,'Smartphone','Electronics','Samsung'),
(103,'Headphones','Accessories','Sony'),
(104,'Keyboard','Accessories','Logitech'),
(105,'Monitor','Electronics','LG');

INSERT INTO Dim_Customer VALUES
(201,'Rahul Sharma','Male',24),
(202,'Priya Patel','Female',28),
(203,'Amit Kumar','Male',31),
(204,'Sneha Joshi','Female',26),
(205,'Rohan Mehta','Male',35);

INSERT INTO Dim_Time VALUES
(301,'2026-01-15','January','Q1',2026),
(302,'2026-02-10','February','Q1',2026),
(303,'2026-03-12','March','Q1',2026),
(304,'2026-04-20','April','Q2',2026),
(305,'2026-05-25','May','Q2',2026);

INSERT INTO Dim_Location VALUES
(401,'Mumbai','Maharashtra','West'),
(402,'Delhi','Delhi','North'),
(403,'Bengaluru','Karnataka','South'),
(404,'Ahmedabad','Gujarat','West'),
(405,'Kolkata','West Bengal','East');

INSERT INTO Fact_Sales VALUES
(1,101,201,301,401,2,120000,5000,20000),
(2,102,202,302,402,1,45000,2000,10000),
(3,103,203,303,403,3,15000,500,4000),
(4,104,204,304,404,5,10000,300,2500),
(5,105,205,305,405,2,50000,1000,12000),
(6,101,202,301,402,1,60000,2500,10000),
(7,102,203,302,401,2,90000,3000,18000),
(8,103,204,303,404,4,20000,700,5000),
(9,104,205,304,403,3,6000,200,1500),
(10,105,201,305,405,1,25000,500,7000);

-- ============================ PART B : OLAP OPERATIONS ============================
-- Step 1: Verify the tables contain data
SELECT '--- STEP 1: VERIFY TABLES ---';
SELECT * FROM Dim_Product;
SELECT * FROM Dim_Customer;
SELECT * FROM Dim_Time;
SELECT * FROM Dim_Location;
SELECT * FROM Fact_Sales;

-- Step 2: SLICE - sales for January 2026 only (one dimension fixed: Time)
SELECT '--- STEP 2: SLICE ---';
SELECT F.Sales_ID, P.Product_Name, T.Month, F.Quantity, F.Sales_Amount
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Time T ON F.Time_ID = T.Time_ID
WHERE T.Month = 'January' AND T.Year = 2026;

-- Step 3: DICE - Electronics products in Maharashtra (two dimensions fixed: Product, Location)
SELECT '--- STEP 3: DICE ---';
SELECT P.Product_Name, C.Customer_Name, C.Gender, L.State, F.Sales_Amount
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
WHERE P.Category = 'Electronics' AND L.State = 'Maharashtra';

-- Step 4: ROLLUP - state-wise total sales + GRAND TOTAL row (SQLite has no ROLLUP, so UNION ALL adds the total row)
SELECT '--- STEP 4: ROLLUP ---';
SELECT L.State, SUM(F.Sales_Amount) AS Total_Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.State
UNION ALL
SELECT 'GRAND TOTAL', SUM(Sales_Amount)
FROM Fact_Sales;

-- Step 5: DRILL-DOWN - city-wise sales for Maharashtra
SELECT '--- STEP 5: DRILL-DOWN ---';
SELECT L.State, L.City, SUM(F.Sales_Amount) AS Total_Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
WHERE L.State = 'Maharashtra'
GROUP BY L.State, L.City;

-- Step 6: PIVOT - Product Category vs Gender (conditional aggregation)
SELECT '--- STEP 6: PIVOT ---';
SELECT P.Category,
       SUM(CASE WHEN C.Gender = 'Male' THEN F.Sales_Amount ELSE 0 END) AS Male,
       SUM(CASE WHEN C.Gender = 'Female' THEN F.Sales_Amount ELSE 0 END) AS Female
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
GROUP BY P.Category;

-- Step 7: Analytical questions
-- a) Highest sales category
SELECT '--- STEP 7a: Highest sales category ---';
SELECT P.Category, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
GROUP BY P.Category
ORDER BY Sales DESC
LIMIT 1;

-- b) City with maximum revenue
SELECT '--- STEP 7b: City with maximum revenue ---';
SELECT L.City, SUM(F.Sales_Amount) AS Revenue
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.City
ORDER BY Revenue DESC
LIMIT 1;

-- c) Customer with highest purchases
SELECT '--- STEP 7c: Customer with highest purchases ---';
SELECT C.Customer_Name, SUM(F.Sales_Amount) AS Purchases
FROM Fact_Sales F
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
GROUP BY C.Customer_Name
ORDER BY Purchases DESC
LIMIT 1;

-- d) Month with highest sales
SELECT '--- STEP 7d: Month with highest sales ---';
SELECT T.Month, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Time T ON F.Time_ID = T.Time_ID
GROUP BY T.Month
ORDER BY Sales DESC
LIMIT 1;

-- e) Best performing region
SELECT '--- STEP 7e: Best performing region ---';
SELECT L.Region, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.Region
ORDER BY Sales DESC
LIMIT 1;
