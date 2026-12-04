-- Experiment 1 : SNOWFLAKE SCHEMA DDL (Oracle) - dimensions split into normalised tables
CREATE TABLE Dim_Brand      (Brand_ID NUMBER(5) PRIMARY KEY, Brand_Name VARCHAR2(30));
CREATE TABLE Dim_Category   (Category_ID NUMBER(5) PRIMARY KEY, Category_Name VARCHAR2(30));
CREATE TABLE Dim_Subcategory(Subcategory_ID NUMBER(5) PRIMARY KEY, Subcategory_Name VARCHAR2(30), Category_ID NUMBER(5) REFERENCES Dim_Category(Category_ID));
CREATE TABLE Dim_Product    (Product_ID NUMBER(5) PRIMARY KEY, Product_Name VARCHAR2(50) NOT NULL, Brand_ID NUMBER(5) REFERENCES Dim_Brand(Brand_ID), Subcategory_ID NUMBER(5) REFERENCES Dim_Subcategory(Subcategory_ID));
CREATE TABLE Dim_Occupation (Occupation_ID NUMBER(5) PRIMARY KEY, Occupation_Name VARCHAR2(30));
CREATE TABLE Dim_Customer   (Customer_ID NUMBER(5) PRIMARY KEY, Customer_Name VARCHAR2(50) NOT NULL, Gender CHAR(1), Age NUMBER(3), Occupation_ID NUMBER(5) REFERENCES Dim_Occupation(Occupation_ID), Customer_Type VARCHAR2(10));
CREATE TABLE Dim_Quarter    (Quarter_ID NUMBER(5) PRIMARY KEY, Quarter_Name VARCHAR2(10), Year NUMBER(4));
CREATE TABLE Dim_Month      (Month_ID NUMBER(5) PRIMARY KEY, Month_Name VARCHAR2(10), Quarter_ID NUMBER(5) REFERENCES Dim_Quarter(Quarter_ID));
CREATE TABLE Dim_Time       (Time_ID NUMBER(5) PRIMARY KEY, Full_Date DATE NOT NULL, Month_ID NUMBER(5) REFERENCES Dim_Month(Month_ID));
CREATE TABLE Dim_Country    (Country_ID NUMBER(5) PRIMARY KEY, Country_Name VARCHAR2(30), Region VARCHAR2(20));
CREATE TABLE Dim_State      (State_ID NUMBER(5) PRIMARY KEY, State_Name VARCHAR2(30), Country_ID NUMBER(5) REFERENCES Dim_Country(Country_ID));
CREATE TABLE Dim_City       (City_ID NUMBER(5) PRIMARY KEY, City_Name VARCHAR2(30), State_ID NUMBER(5) REFERENCES Dim_State(State_ID));
CREATE TABLE Dim_Location   (Location_ID NUMBER(5) PRIMARY KEY, Store_Name VARCHAR2(40), City_ID NUMBER(5) REFERENCES Dim_City(City_ID));
CREATE TABLE Fact_Sales (
    Sales_ID NUMBER(6) PRIMARY KEY,
    Product_ID NUMBER(5) REFERENCES Dim_Product(Product_ID),
    Customer_ID NUMBER(5) REFERENCES Dim_Customer(Customer_ID),
    Time_ID NUMBER(5) REFERENCES Dim_Time(Time_ID),
    Location_ID NUMBER(5) REFERENCES Dim_Location(Location_ID),
    Quantity NUMBER(4), Sales_Amount NUMBER(12,2), Discount NUMBER(10,2), Profit NUMBER(12,2));
