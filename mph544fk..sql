
--- CREATING DATABASE
CREATE DATABASE SuperMart_Db;
USE SuperMart_Db;


--- CREATING CUSTOMER INFORMATION TABLE
CREATE TABLE Customers(CustomerId INT IDENTITY PRIMARY KEY NOT NULL,
FirstName VARCHAR(20) NOT NULL,
LastName VARCHAR(20) NOT NULL, 
City VARCHAR(20) NOT NULL, 
Phone VARCHAR(10),
Email VARCHAR (MAX)NOT NULL);


--- CREATING ORDERS TABLE WITH CUSTOMER ID AS FOREIGN KEY
CREATE TABLE Orders (OrderId INT IDENTITY PRIMARY KEY NOT NULL,
CustomerId INT NOT NULL,
OrderDate DATE NOT NULL,
StatusCode VARCHAR(1)NOT NULL,
TotalAmount INT NOT NULL,
FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId));


---CREATING PROCEEDURE FOR CUSTOMER INFORMATION FOR SIMPLER QUERY
CREATE PROCEDURE PsCustomerInformation 
@NAME VARCHAR(20),@SURNAME VARCHAR(20),@CITY VARCHAR(20),@PHONE VARCHAR(10),@EMAIL VARCHAR(MAX)
AS 
BEGIN

INSERT INTO Customers VALUES (@NAME,@SURNAME,@CITY,@PHONE,@EMAIL);

END;

--- CREATING STORED PROCEDURE FOR SIMPLER ORDER QUERY 
CREATE PROCEDURE PsOrder
    @ID INT,
    @DATE DATE,
    @STATUS VARCHAR(1),
    @TOTAL INT
AS 
BEGIN 
SET NOCOUNT ON;
INSERT INTO Orders VALUES (@ID,@DATE, @STATUS, @TOTAL);
END;


--- ENTERING CUSTOMER INFORMATION 
PsCustomerInfo 'ELLIOT','MOSOEU','JOHANNESBURG','0780345394','MOSOEUSIPHELELE@GMAIL.COM';

PsCustomerInfo  'ATHENKOSI','KALASHE',' EAST LONDON','0712345678','ATHIKALASHE@GMAIL.COM';

PsCustomerInfo 'UNITY','MONTSHANE','POLOKWANE','0823456781','MONTSHANE037@OUTLOOK.COM';

PsCustomerInfo 'sandile','dlangalala','new castle',NULL,'mrdlangalala09@gmail.com';

PsCustomerInfo 'sondiya ','melivane','dundee',NULL,'sondiya083@gmail.com';

PsCustomerInfo 'MANDLA','NKOSI','JOZINI',NULL,'MANDLANKOSI01@GMAIL.COM';

PsCustomerInfo 'ronald','gaditse','bloemfontein','07954567698','RONDADJ@GMAIL.COM';


---ENTERING ORDER INFORMATION
PsOrder 1,'2026-08-04','P',500 ;

PsOrder 1,'2026-04-24','D',345 ;

PsOrder 3,'2026-07-30','C',97;

PsOrder 3,'2026-09-17','P',55;

PsOrder 5,'2026-04-24','D',250;

PsOrder 6,'2026-12-25','P',276;

PsOrder 2,'2026-11-10','C',109;

PsOrder 2,'2026-02-22','D',986;

PsOrder 5,'2026-02-28','C',278;

PsOrder 1,'2026-07-01','C',765;

PsOrder 3,'2026-02-13','C',345;


---DISPLAYING INFO FOR CUSTOMER INFORMATION USING STORED PROCEDURE
CREATE PROCEDURE PsDisplayInfo
AS
BEGIN
SELECT CustomerId,FirstName + ' ' + LastName AS CustomerName,City,COALESCE(Phone, 'No Phone Number') AS 'Phone Number'FROM Customers;
END

--- CHECKING THE STORED PROCEDURE FOR DISPLAYING ORDER INFORMATION
PsDisplayInfo


---CREATING A STORED PROCEDURE FOR DISPLAYING INFO FOR CITIES IN GAUTENG

CREATE PROCEDURE PsDisplayGPInfo
AS
BEGIN

SELECT FirstName + ' ' + LastName AS 'Full Name', Email, City FROM Customers WHERE City IN ('Johannesburg', 'Joburg', 'Pretoria');

END;

--- CHECKING THE STORED PROCEDURE FOR DISPLAYING INFO FOR DISPLSAYING INFO FOR GAUTENG CITIES
PsDisplayGPInfo

--- DISPLAYING ORDERS BY DATE 

SELECT OrderId,CustomerId,OrderDate, StatusCode,TotalAmount FROM Orders WHERE OrderDate BETWEEN '2026-01-01' AND '2026-03-31';


---  USING THE INNER JOIN  
SELECT c.FirstName + ' ' + c.LastName AS [Customer Name], o.OrderID, o.OrderDate, o.TotalAmount FROM Customers AS c INNER JOIN Orders AS o ON c.CustomerID = o.CustomerID;


--- USING LEFT JOIN
SELECT c.FirstName + ' ' + c.LastName AS [Customer Name], o.OrderID, o.OrderDate, o.TotalAmount FROM  Customers AS c LEFT JOIN  Orders AS o ON c.CustomerID = o.CustomerID;


--- USING RIGHT JOIN
SELECT c.FirstName + ' ' + c.LastName AS [Customer Name], o.OrderID, o.OrderDate, o.TotalAmount FROM  Customers AS c RIGHT JOIN  Orders AS o ON c.CustomerID = o.CustomerID;


---USING FULL OUTER JOIN
SELECT  c.FirstName + ' ' + c.LastName AS [Customer Name], o.OrderID, o.OrderDate, o.TotalAmount FROM Customers AS c FULL JOIN Orders AS o ON c.CustomerID = o.CustomerID;


--- DISPLAYIN THE CUSTOMER NAMES IN UPPER CASE AND THE LENGTH OF THE FIRST NAMES IN ACSENDING ORDER

SELECT UPPER(FirstName + ' ' + LastName) AS [Customer Name] ,City, LEN(FirstName) AS [First Name Length]


FROM Customers ORDER BY FirstName ASC ;


--- GRUOPING CUSTOMERS BY CITIES

SELECT City, COUNT(CustomerId) AS TotalCustomers FROM Customers GROUP BY City;


---CALCULATING NUMBER OF ORDERS,TOTAL AVARAGE OF ORRDERS AND HIGHEST AMOUNT IN AN ORDER 

SELECT  COUNT(OrderID) AS 'Total Orders', 
AVG(TotalAmount) AS 'Average Order Amount',
MAX(TotalAmount) AS 'Highest Order Amount',
MIN(TotalAmount) AS 'Lowest Order Amount' FROM Orders;

---CHECKING ORDER DATES AND STATUSES , AND CALCULATING WHEN AN ORDER HAS BEEN SHIPPED OR HAS TO BE SHIPPED 
SELECT  OrderId, OrderDate, YEAR(OrderDate) AS 'Order Year',
MONTH(OrderDate) AS 'Order Month', 
DATEDIFF(day, OrderDate, GETDATE()) AS 'Days Since Order' FROM Orders;

---CREATING A CUSTOMER ORDER VIEW
CREATE VIEW CustomerOrders AS
SELECT 
    c.FirstName + ' ' + c.LastName AS [Customer Name],
    o.OrderDate,
    o.TotalAmount
FROM 
    Customers AS c
INNER JOIN 
    Orders AS o ON c.CustomerID = o.CustomerID;


  --- A COMMON TABLE EXPRESSION THAT CALCULATES THE NUMBER OF ORDERS PER CUSTOMER

  WITH CustomerOrderCount AS (
    SELECT 
        CustomerID,
        COUNT(OrderID) AS NumberOfOrders
    FROM 
        Orders
    GROUP BY 
        CustomerID
)
SELECT 
    c.FirstName + ' ' + c.LastName AS [Customer Name],
    COALESCE(coc.NumberOfOrders, 0) AS [Number of Orders]
FROM 
    Customers AS c
LEFT JOIN 
    CustomerOrderCount AS coc ON c.CustomerID = coc.CustomerID;


   --- CREATING A STORED PROCEDURE  THAT ACCEPTS CUSTOMER ID AND RETURNS CUSTOMER ORDER INFORMATION

   CREATE PROCEDURE GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        OrderID, OrderDate, StatusCode, TotalAmount
FROM 
        Orders
    WHERE 
        CustomerID = @CustomerID;
END;

--- TESTING THE STORED PROCEDURE FOR CHECKING ORDERS BY CUSTOMER ID
GetCustomerOrders 1
