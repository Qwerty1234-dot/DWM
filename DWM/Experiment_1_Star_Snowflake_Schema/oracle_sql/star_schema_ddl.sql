-- Experiment 1 : STAR SCHEMA DDL (Oracle) - reference implementation of the design
CREATE TABLE Dim_Product  (Product_ID NUMBER(5) PRIMARY KEY, Product_Name VARCHAR2(50) NOT NULL, Brand VARCHAR2(30), Category VARCHAR2(30), Subcategory VARCHAR2(30));
CREATE TABLE Dim_Customer (Customer_ID NUMBER(5) PRIMARY KEY, Customer_Name VARCHAR2(50) NOT NULL, Gender CHAR(1), Age NUMBER(3), Occupation VARCHAR2(30), Customer_Type VARCHAR2(10));
CREATE TABLE Dim_Time     (Time_ID NUMBER(5) PRIMARY KEY, Full_Date DATE NOT NULL, Month_No NUMBER(2), Month_Name VARCHAR2(10), Quarter NUMBER(1), Year NUMBER(4));
CREATE TABLE Dim_Location (Location_ID NUMBER(5) PRIMARY KEY, Store_Name VARCHAR2(40), City VARCHAR2(30), State VARCHAR2(30), Country VARCHAR2(30), Region VARCHAR2(20));
CREATE TABLE Fact_Sales (
    Sales_ID NUMBER(6) PRIMARY KEY,
    Product_ID NUMBER(5) REFERENCES Dim_Product(Product_ID),
    Customer_ID NUMBER(5) REFERENCES Dim_Customer(Customer_ID),
    Time_ID NUMBER(5) REFERENCES Dim_Time(Time_ID),
    Location_ID NUMBER(5) REFERENCES Dim_Location(Location_ID),
    Quantity NUMBER(4), Sales_Amount NUMBER(12,2), Discount NUMBER(10,2), Profit NUMBER(12,2));
