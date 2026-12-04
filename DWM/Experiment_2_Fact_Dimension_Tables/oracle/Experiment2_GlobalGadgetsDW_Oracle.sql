-- Experiment 2 : Fact and Dimension tables - GlobalGadgets Data Warehouse (MySQL Workbench)
-- ORACLE VERSION of the MySQL script (same simple queries; only the differences Oracle needs)
--  * Oracle has no "CREATE DATABASE / USE": a database for a practical = a schema (user).
--    Run once as SYSTEM  (choose your own password):
--        CREATE USER globalgadgetsdw IDENTIFIED BY "<your_password>";
--        GRANT CONNECT, RESOURCE, UNLIMITED TABLESPACE TO globalgadgetsdw;
--    then connect as globalgadgetsdw  (Oracle 12c+ CDB may need first:  ALTER SESSION SET "_ORACLE_SCRIPT"=TRUE; )
--  * Date is a reserved word in Oracle -> column renamed Full_Date
--  * Oracle does not allow INSERT ... VALUES (..),(..) -> one INSERT per row
--  * LIMIT 1 -> FETCH FIRST 1 ROWS ONLY (Oracle 12c or newer)
--  * Date values are written as DATE 'yyyy-mm-dd'

-- Step 1: Database = your schema (see note at the top)

-- Step 2: Dimension tables
CREATE TABLE Dim_Product (
   Product_ID INT PRIMARY KEY,
   Product_Name VARCHAR2(100),
   Category VARCHAR2(50),
   Brand VARCHAR2(50)
);

CREATE TABLE Dim_Customer (
   Customer_ID INT PRIMARY KEY,
   Customer_Name VARCHAR2(100),
   Gender VARCHAR2(10),
   Age INT
);

CREATE TABLE Dim_Time (
   Time_ID INT PRIMARY KEY,
   Full_Date DATE,
   Month VARCHAR2(20),
   Quarter VARCHAR2(10),
   Year INT
);

CREATE TABLE Dim_Location (
   Location_ID INT PRIMARY KEY,
   City VARCHAR2(50),
   State VARCHAR2(50),
   Region VARCHAR2(50)
);

-- Step 3: Fact table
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

-- Step 4: Insert records
INSERT INTO Dim_Product VALUES (101,'Laptop','Electronics','Dell');
INSERT INTO Dim_Product VALUES (102,'Smartphone','Electronics','Samsung');
INSERT INTO Dim_Product VALUES (103,'Headphones','Accessories','Sony');
INSERT INTO Dim_Product VALUES (104,'Keyboard','Accessories','Logitech');
INSERT INTO Dim_Product VALUES (105,'Monitor','Electronics','LG');
INSERT INTO Dim_Customer VALUES (201,'Rahul Sharma','Male',24);
INSERT INTO Dim_Customer VALUES (202,'Priya Patel','Female',28);
INSERT INTO Dim_Customer VALUES (203,'Amit Kumar','Male',31);
INSERT INTO Dim_Customer VALUES (204,'Sneha Joshi','Female',26);
INSERT INTO Dim_Customer VALUES (205,'Rohan Mehta','Male',35);
INSERT INTO Dim_Time VALUES (301,DATE '2026-01-15','January','Q1',2026);
INSERT INTO Dim_Time VALUES (302,DATE '2026-02-10','February','Q1',2026);
INSERT INTO Dim_Time VALUES (303,DATE '2026-03-12','March','Q1',2026);
INSERT INTO Dim_Time VALUES (304,DATE '2026-04-20','April','Q2',2026);
INSERT INTO Dim_Time VALUES (305,DATE '2026-05-25','May','Q2',2026);
INSERT INTO Dim_Location VALUES (401,'Mumbai','Maharashtra','West');
INSERT INTO Dim_Location VALUES (402,'Delhi','Delhi','North');
INSERT INTO Dim_Location VALUES (403,'Bengaluru','Karnataka','South');
INSERT INTO Dim_Location VALUES (404,'Ahmedabad','Gujarat','West');
INSERT INTO Dim_Location VALUES (405,'Kolkata','West Bengal','East');
INSERT INTO Fact_Sales VALUES (1,101,201,301,401,2,120000,5000,20000);
INSERT INTO Fact_Sales VALUES (2,102,202,302,402,1,45000,2000,10000);
INSERT INTO Fact_Sales VALUES (3,103,203,303,403,3,15000,500,4000);
INSERT INTO Fact_Sales VALUES (4,104,204,304,404,5,10000,300,2500);
INSERT INTO Fact_Sales VALUES (5,105,205,305,405,2,50000,1000,12000);
INSERT INTO Fact_Sales VALUES (6,101,202,301,402,1,60000,2500,10000);
INSERT INTO Fact_Sales VALUES (7,102,203,302,401,2,90000,3000,18000);
INSERT INTO Fact_Sales VALUES (8,103,204,303,404,4,20000,700,5000);
INSERT INTO Fact_Sales VALUES (9,104,205,304,403,3,6000,200,1500);
INSERT INTO Fact_Sales VALUES (10,105,201,305,405,1,25000,500,7000);
COMMIT;

-- Step 5: Display dimension tables
SELECT * FROM Dim_Product;
SELECT * FROM Dim_Customer;
SELECT * FROM Dim_Time;
SELECT * FROM Dim_Location;

-- Step 6: Display fact table
SELECT * FROM Fact_Sales;

-- Step 7: Verify relationships (JOIN)
SELECT F.Sales_ID, P.Product_Name, C.Customer_Name, T.Month, L.City,
       F.Quantity, F.Sales_Amount, F.Profit
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
JOIN Dim_Time T ON F.Time_ID = T.Time_ID
JOIN Dim_Location L ON F.Location_ID = L.Location_ID;

-- Step 8: Analytical queries
-- Query 1 : Total sales amount
SELECT SUM(Sales_Amount) AS Total_Sales
FROM Fact_Sales;

-- Query 2 : Product-wise sales
SELECT P.Product_Name, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
GROUP BY P.Product_Name;

-- Query 3 : Region-wise sales
SELECT L.Region, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.Region;

-- Query 4 : Monthly sales
SELECT T.Month, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Time T ON F.Time_ID = T.Time_ID
GROUP BY T.Month;

-- Query 5 : Customer-wise purchases
SELECT C.Customer_Name, SUM(F.Sales_Amount) AS Purchases
FROM Fact_Sales F
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
GROUP BY C.Customer_Name;

-- Query 6 : Highest-selling product (by quantity sold)
SELECT P.Product_Name, SUM(F.Quantity) AS Total_Quantity
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
GROUP BY P.Product_Name
ORDER BY Total_Quantity DESC
FETCH FIRST 1 ROWS ONLY;

-- Query 7 : City generating the highest revenue
SELECT L.City, SUM(F.Sales_Amount) AS Revenue
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.City
ORDER BY Revenue DESC
FETCH FIRST 1 ROWS ONLY;

-- Query 8 : Total profit
SELECT SUM(Profit) AS Total_Profit
FROM Fact_Sales;
