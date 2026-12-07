-- =====================================================================
-- SCO206 PRACTICAL TEST - GROUP WORK  (Part B: MySQL)
-- Scenario : Tumaini Grocery Shop  -  Group 4   (extended schema)
-- Members  : James Wamaguru
--            Wanja Mwangi
--            Sheeana Boy
--            Matthias Muuo
--            Rael Nicole
-- =====================================================================
-- Original entities : SUPPLIER, CUSTOMER, PRODUCT, SALE, SALEITEM
-- Added entities    : EMPLOYEE      - owner / shop assistants who record work
--                     PURCHASE      - restocking order from a supplier
--                     PURCHASEITEM - each product line in a purchase
--                     PAYMENT       - cash / M-Pesa payment for a sale
-- All money amounts are in Kenya Shillings (KSh).
-- Added attribute   : PRODUCT.CostPrice (buying price) -> lets us compute profit
-- =====================================================================


-- ---------------------------------------------------------------------
-- TASK 1: Identify the key for each entity and create the physical DB
-- ---------------------------------------------------------------------
--   Entity         Primary key                 Foreign key(s)
--   SUPPLIER       SupplierID                 -
--   CUSTOMER       CustomerID                 -
--   EMPLOYEE       EmployeeID                 -
--   PRODUCT        ProductID                  SupplierID -> SUPPLIER
--   PURCHASE       PurchaseID                 SupplierID -> SUPPLIER
--                                              EmployeeID -> EMPLOYEE
--   PURCHASEITEM  PurchaseItemID              PurchaseID -> PURCHASE
--                                              ProductID  -> PRODUCT
--   SALE           SaleID                     CustomerID -> CUSTOMER
--                                              EmployeeID -> EMPLOYEE
--   SALEITEM      SaleItemID                  SaleID     -> SALE
--                                              ProductID  -> PRODUCT
--   PAYMENT        PaymentID                  SaleID     -> SALE
-- ---------------------------------------------------------------------

DROP DATABASE IF EXISTS tumaini_grocery;
CREATE DATABASE tumaini_grocery;
USE tumaini_grocery;

CREATE TABLE supplier (
    SupplierID   INT          NOT NULL,
    Name          VARCHAR(60)  NOT NULL,
    PhoneNumber  VARCHAR(15)  NOT NULL,
    PRIMARY KEY (SupplierID)
);

CREATE TABLE customer (
    CustomerID   INT          NOT NULL,
    Name          VARCHAR(60)  NOT NULL,
    PhoneNumber  VARCHAR(15),
    PRIMARY KEY (CustomerID)
);

CREATE TABLE employee (
    EmployeeID   INT          NOT NULL,
    Name          VARCHAR(60)  NOT NULL,
    Role          VARCHAR(30)  NOT NULL,     -- Owner / Shop Assistant ...
    PhoneNumber  VARCHAR(15),
    PRIMARY KEY (EmployeeID)
);


-- ---------------------------------------------------------------------
-- TASK 2: Create and define relationships (foreign keys)
--   SUPPLIER  1 ---< PRODUCT        (supplies)
--   SUPPLIER  1 ---< PURCHASE       (receives order)
--   EMPLOYEE  1 ---< PURCHASE       (places)
--   PURCHASE  1 ---< PURCHASEITEM  (contains)
--   PRODUCT   1 ---< PURCHASEITEM  (is restocked in)
--   CUSTOMER  1 ---< SALE           (makes)
--   EMPLOYEE  1 ---< SALE           (records)
--   SALE      1 ---< SALEITEM      (contains)
--   PRODUCT   1 ---< SALEITEM      (appears in)
--   SALE      1 ---< PAYMENT        (is paid by)
-- ---------------------------------------------------------------------

CREATE TABLE product (
    ProductID    INT           NOT NULL,
    SupplierID   INT           NOT NULL,
    Name          VARCHAR(60)   NOT NULL,
    CostPrice    DECIMAL(10,2) NOT NULL,    -- buying Price
    UnitPrice    DECIMAL(10,2) NOT NULL,    -- selling Price
    StockQty     INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (ProductID),
    CONSTRAINT fk_product_supplier
        FOREIGN KEY (SupplierID) REFERENCES supplier (SupplierID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE purchase (
    PurchaseID    INT           NOT NULL,
    SupplierID    INT           NOT NULL,
    EmployeeID    INT           NOT NULL,
    PurchaseDate  DATE          NOT NULL,
    TotalCost     DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (PurchaseID),
    CONSTRAINT fk_purchase_supplier
        FOREIGN KEY (SupplierID) REFERENCES supplier (SupplierID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_purchase_employee
        FOREIGN KEY (EmployeeID) REFERENCES employee (EmployeeID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE purchaseitem (
    PurchaseItemID INT        NOT NULL AUTO_INCREMENT,
    PurchaseID  INT           NOT NULL,
    ProductID   INT           NOT NULL,
    Quantity     INT           NOT NULL,
    UnitCost    DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (PurchaseItemID),
    CONSTRAINT fk_purchaseitem_purchase
        FOREIGN KEY (PurchaseID) REFERENCES purchase (PurchaseID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_purchaseitem_product
        FOREIGN KEY (ProductID) REFERENCES product (ProductID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE sale (
    SaleID       INT           NOT NULL,
    CustomerID   INT           NOT NULL,
    EmployeeID   INT           NOT NULL,
    SaleDate     DATE          NOT NULL,
    TotalAmount  DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (SaleID),
    CONSTRAINT fk_sale_customer
        FOREIGN KEY (CustomerID) REFERENCES customer (CustomerID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sale_employee
        FOREIGN KEY (EmployeeID) REFERENCES employee (EmployeeID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE saleitem (
    SaleItemID INT           NOT NULL AUTO_INCREMENT,
    SaleID     INT           NOT NULL,
    ProductID  INT           NOT NULL,
    Quantity    INT           NOT NULL,
    Price       DECIMAL(10,2) NOT NULL,      -- selling Price per unit at time of sale
    PRIMARY KEY (SaleItemID),
    CONSTRAINT fk_saleitem_sale
        FOREIGN KEY (SaleID) REFERENCES sale (SaleID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_saleitem_product
        FOREIGN KEY (ProductID) REFERENCES product (ProductID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE payment (
    PaymentID      INT           NOT NULL,
    SaleID         INT           NOT NULL,
    PaymentDate    DATE          NOT NULL,
    Amount          DECIMAL(10,2) NOT NULL,
    PaymentMethod  VARCHAR(20)   NOT NULL,  -- 'Cash' or 'M-Pesa'
    MpesaCode      VARCHAR(12),             -- NULL for cash payments
    PRIMARY KEY (PaymentID),
    CONSTRAINT fk_payment_sale
        FOREIGN KEY (SaleID) REFERENCES sale (SaleID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Show the structure (useful during the demo)
SHOW TABLES;
DESCRIBE purchaseitem;


-- ---------------------------------------------------------------------
-- TASK 3: Enter 7 entries in each table
-- (parent tables first, then child tables)
-- ---------------------------------------------------------------------

INSERT INTO supplier (SupplierID, Name, PhoneNumber) VALUES
(1, 'Mlima Dairy Ltd',          '0712345601'),
(2, 'Baraka Bakers',            '0722345602'),
(3, 'Jamii Millers',            '0733345603'),
(4, 'Sukari Distributors',      '0701345604'),
(5, 'Pwani Oils Ltd',           '0745345605'),
(6, 'Kirinyaga Fresh Produce',  '0798345606'),
(7, 'Neema Beverages',          '0110345607');

INSERT INTO customer (CustomerID, Name, PhoneNumber) VALUES
(1, 'Grace Wanjiru',   '0711000111'),
(2, 'Peter Otieno',    '0722000222'),
(3, 'Mary Achieng',    '0733000333'),
(4, 'John Kamau',      '0744000444'),
(5, 'Faith Njeri',     '0755000555'),
(6, 'Brian Kiptoo',    '0766000666'),
(7, 'Esther Mutua',    '0777000777');

INSERT INTO employee (EmployeeID, Name, Role, PhoneNumber) VALUES
(1, 'Wanjiku Kariuki', 'Owner',          '0700111001'),
(2, 'Kevin Mwangi',    'Shop Assistant', '0700111002'),
(3, 'Lucy Wambui',     'Shop Assistant', '0700111003'),
(4, 'Daniel Ouma',     'Shop Assistant', '0700111004'),
(5, 'Agnes Chebet',    'Cashier',        '0700111005'),
(6, 'Samuel Kioko',    'Storekeeper',    '0700111006'),
(7, 'Ruth Nyambura',   'Shop Assistant', '0700111007');

-- StockQty = quantity purchased - quantity sold
INSERT INTO product (ProductID, SupplierID, Name, CostPrice, UnitPrice, StockQty) VALUES
(1, 1, 'Fresh Milk 500ml',   50.00,  60.00, 44),
(2, 2, 'White Bread 400g',   55.00,  65.00, 27),
(3, 3, 'Maize Flour 2kg',   150.00, 180.00, 18),
(4, 4, 'Sugar 1kg',         135.00, 160.00, 13),
(5, 5, 'Cooking Oil 1L',    290.00, 330.00, 19),
(6, 6, 'Tomatoes 1kg',       90.00, 120.00,  8),
(7, 7, 'Soda 500ml',         55.00,  70.00, 54);

INSERT INTO purchase (PurchaseID, SupplierID, EmployeeID, PurchaseDate, TotalCost) VALUES
(1, 1, 1, '2026-11-20', 2400.00),
(2, 2, 1, '2026-11-20', 1650.00),
(3, 3, 6, '2026-11-21', 3000.00),
(4, 4, 1, '2026-11-21', 2025.00),
(5, 5, 6, '2026-11-22', 5800.00),
(6, 6, 1, '2026-11-23',  900.00),
(7, 7, 6, '2026-11-23', 3300.00);

INSERT INTO purchaseitem (PurchaseID, ProductID, Quantity, UnitCost) VALUES
(1, 1, 48,  50.00),
(2, 2, 30,  55.00),
(3, 3, 20, 150.00),
(4, 4, 15, 135.00),
(5, 5, 20, 290.00),
(6, 6, 10,  90.00),
(7, 7, 60,  55.00);

INSERT INTO sale (SaleID, CustomerID, EmployeeID, SaleDate, TotalAmount) VALUES
(1, 1, 2, '2026-11-25', 240.00),
(2, 2, 3, '2026-11-26', 360.00),
(3, 3, 2, '2026-11-27', 195.00),
(4, 4, 4, '2026-11-28', 330.00),
(5, 5, 5, '2026-11-29', 320.00),
(6, 6, 7, '2026-11-30', 420.00),
(7, 7, 3, '2026-12-01', 240.00);

INSERT INTO saleitem (SaleID, ProductID, Quantity, Price) VALUES
(1, 1, 4,  60.00),
(2, 3, 2, 180.00),
(3, 2, 3,  65.00),
(4, 5, 1, 330.00),
(5, 4, 2, 160.00),
(6, 7, 6,  70.00),
(7, 6, 2, 120.00);

INSERT INTO payment (PaymentID, SaleID, PaymentDate, Amount, PaymentMethod, MpesaCode) VALUES
(1, 1, '2026-11-25', 240.00, 'Cash',   NULL),
(2, 2, '2026-11-26', 360.00, 'M-Pesa', 'SKQ1A2B3C4'),
(3, 3, '2026-11-27', 195.00, 'Cash',   NULL),
(4, 4, '2026-11-28', 330.00, 'M-Pesa', 'SKR5D6E7F8'),
(5, 5, '2026-11-29', 320.00, 'M-Pesa', 'SKS9G1H2J3'),
(6, 6, '2026-11-30', 420.00, 'Cash',   NULL),
(7, 7, '2026-12-01', 240.00, 'M-Pesa', 'SKT4K5L6M7');

-- Confirm 7 rows in each table
SELECT 'supplier'       AS TableName, COUNT(*) AS RecordCount FROM supplier
UNION ALL SELECT 'customer',       COUNT(*) FROM customer
UNION ALL SELECT 'employee',       COUNT(*) FROM employee
UNION ALL SELECT 'product',        COUNT(*) FROM product
UNION ALL SELECT 'purchase',       COUNT(*) FROM purchase
UNION ALL SELECT 'purchaseitem',  COUNT(*) FROM purchaseitem
UNION ALL SELECT 'sale',           COUNT(*) FROM sale
UNION ALL SELECT 'saleitem',      COUNT(*) FROM saleitem
UNION ALL SELECT 'payment',        COUNT(*) FROM payment;


-- ---------------------------------------------------------------------
-- TASK 4: Select query based on ONE table
-- Low-stock list (daily report): products with fewer than 20 in stock
-- ---------------------------------------------------------------------
SELECT ProductID, Name, UnitPrice, StockQty
FROM   product
WHERE  StockQty < 20
ORDER  BY StockQty ASC;


-- ---------------------------------------------------------------------
-- TASK 5: Select query based on 2 or 3 tables
-- Daily sales report: what was sold, who served, how it was paid
-- (tables: sale, employee, payment)
-- ---------------------------------------------------------------------
SELECT s.SaleID,
       s.SaleDate,
       e.Name           AS ServedBy,
       pm.Amount,
       pm.PaymentMethod,
       pm.MpesaCode
FROM   sale s
       JOIN employee e  ON e.EmployeeID = s.EmployeeID
       JOIN payment  pm ON pm.SaleID    = s.SaleID
ORDER  BY s.SaleDate;

-- (extra 3-table example) Purchases from each supplier (weekly report)
SELECT sp.Name         AS Supplier,
       pu.PurchaseDate,
       pr.Name         AS Product,
       pi.Quantity,
       pi.UnitCost
FROM   purchase pu
       JOIN supplier      sp ON sp.SupplierID = pu.SupplierID
       JOIN purchaseitem pi ON pi.PurchaseID = pu.PurchaseID
       JOIN product       pr ON pr.ProductID  = pi.ProductID
ORDER  BY sp.Name;


-- ---------------------------------------------------------------------
-- TASK 6: Query with a computed field
-- Profit on each item sold = quantity x (selling price - cost price)
-- ---------------------------------------------------------------------
SELECT s.SaleID,
       s.SaleDate,
       p.Name                                   AS Product,
       si.Quantity,
       si.Price                                 AS SellingPrice,
       p.CostPrice,
       si.Quantity * si.Price                   AS Revenue,
       si.Quantity * p.CostPrice               AS Cost,
       si.Quantity * (si.Price - p.CostPrice)  AS Profit
FROM   saleitem si
       JOIN sale    s ON s.SaleID    = si.SaleID
       JOIN product p ON p.ProductID = si.ProductID
ORDER  BY s.SaleDate;

-- (extra computed-field example) Monthly profit summary
SELECT DATE_FORMAT(s.SaleDate, '%Y-%m')               AS SaleMonth,
       SUM(si.Quantity * si.Price)                      AS TotalRevenue,
       SUM(si.Quantity * p.CostPrice)                  AS TotalCost,
       SUM(si.Quantity * (si.Price - p.CostPrice))     AS TotalProfit
FROM   saleitem si
       JOIN sale    s ON s.SaleID    = si.SaleID
       JOIN product p ON p.ProductID = si.ProductID
GROUP  BY DATE_FORMAT(s.SaleDate, '%Y-%m');

-- (extra computed-field example) Stock value of each product
SELECT Name, CostPrice, StockQty, CostPrice * StockQty AS StockValue
FROM   product
ORDER  BY StockValue DESC;
