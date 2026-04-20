CREATE TABLE Customers (
  CustomerID int,
  CustomerName varchar(255),
  ContactName varchar(255),
  Country varchar(255)
);

CREATE TABLE Orders (
  OrderID int,
  CustomerID int,
  OrderDate datetime
);

CREATE TABLE Products (
  ProductID int,
  ProductName varchar(255),
  SupplierID int
);

CREATE TABLE Suppliers (
  SupplierID int,
  SupplierName varchar(255),
  ContactName varchar(255)
);

INSERT INTO Customers (CustomerID, CustomerName, ContactName, Country)
VALUES
(1, 'John Doe', 'John Doe', 'USA'),
(2, 'Jane Doe', 'Jane Doe', 'Canada'),
(3, 'Bob Smith', 'Bob Smith', 'Mexico');

INSERT INTO Orders (OrderID, CustomerID, OrderDate)
VALUES
(1, 1, '2022-01-01'),
(2, 1, '2022-01-15'),
(3, 2, '2022-02-01');

INSERT INTO Products (ProductID, ProductName, SupplierID)
VALUES
(1, 'Product A', 1),
(2, 'Product B', 2),
(3, 'Product C', 3);

INSERT INTO Suppliers (SupplierID, SupplierName, ContactName)
VALUES
(1, 'Supplier A', 'John Doe'),
(2, 'Supplier B', 'Jane Doe'),
(3, 'Supplier C', 'Bob Smith');

MERGE INTO Customers AS target
USING (
  SELECT CustomerID, CustomerName, ContactName, Country
  FROM (
    SELECT CustomerID, CustomerName, ContactName, Country,
    ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY CustomerID) AS row_num
    FROM Customers
  ) AS subquery
  WHERE row_num = 1
) AS source
ON target.CustomerID = source.CustomerID
WHEN MATCHED THEN
  UPDATE SET target.CustomerName = source.CustomerName, target.ContactName = source.ContactName, target.Country = source.Country
WHEN NOT MATCHED THEN
  INSERT (CustomerID, CustomerName, ContactName, Country)
  VALUES (source.CustomerID, source.CustomerName, source.ContactName, source.Country);

SELECT * FROM Customers;

MERGE INTO Orders AS target
USING (
  SELECT OrderID, CustomerID, OrderDate
  FROM (
    SELECT OrderID, CustomerID, OrderDate,
    ROW_NUMBER() OVER (PARTITION BY OrderID ORDER BY OrderID) AS row_num
    FROM Orders
  ) AS subquery
  WHERE row_num = 1
) AS source
ON target.OrderID = source.OrderID
WHEN MATCHED THEN
  UPDATE SET target.CustomerID = source.CustomerID, target.OrderDate = source.OrderDate
WHEN NOT MATCHED THEN
  INSERT (OrderID, CustomerID, OrderDate)
  VALUES (source.OrderID, source.CustomerID, source.OrderDate);

SELECT * FROM Orders;

SELECT c.CustomerName, o.OrderID, p.ProductName, s.SupplierName
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN Products p ON o.OrderID = p.ProductID
JOIN Suppliers s ON p.SupplierID = s.SupplierID;