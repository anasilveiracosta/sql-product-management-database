-- SECTION A: THE DATABASE
-- In this section, we are going to create the database and populate it with our table information.

create database clothing_store; -- New Database created
use clothing_store;
-- ---------------------------------------------------------------------------------------------------
-- Creating the tables (Categories, Sizes, Products)

CREATE TABLE Categories (
    cat_id INT PRIMARY KEY, -- PK 
    cat_name VARCHAR(50) NOT NULL, -- NOT NULL constraint.
    cat_description VARCHAR(255)
);

CREATE TABLE Sizes (
    size_id INT PRIMARY KEY, -- PK 
    size_label VARCHAR(5) NOT NULL, -- NOT NULL constraint.
    size_description VARCHAR(50)
);

CREATE TABLE Products (
    prod_id INT PRIMARY KEY, -- PK
    prod_name VARCHAR(100) NOT NULL, -- NOT NULL constraint.
    cat_id INT NOT NULL, -- FK
    size_id INT NOT NULL, -- FK
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0), -- NOT NULL constraint, CHECK constraint to ensure no negative value.
    num_items INT NOT NULL,
    status_active BOOLEAN NOT NULL, -- Boolean active status TRUE/FALSE
    created_at DATE DEFAULT (CURRENT_DATE), -- Default value constraint. It'll auto insert the current date if no date is inserted manually.
    FOREIGN KEY (cat_id) REFERENCES Categories(cat_id), 
    FOREIGN KEY (size_id) REFERENCES Sizes(size_id)
);
-- ---------------------------------------------------------------------------------------------------
-- Inserting table data
-- Categories
INSERT INTO Categories 
(cat_id, cat_name, cat_description)
VALUES
(101, 'Dress', 'All kinds of dresses'),
(102, 'Top', 'Blouses, shirts and t-shirts'),
(103, 'Bottom', 'Skirts, shorts, trousers'),
(104, 'Outerwear', 'Jackets and coats'),
(105, 'Activewear', 'Gym and yoga wear'),
(106, 'Accessorie', 'Bags, hats, jewellery'),
(107, 'Swimwear', 'Bikinis, swimsuit '),
(108, 'Underwear', 'Bra, panties, thongs');

-- Sizes
INSERT INTO Sizes 
(size_id, size_label, size_description)
VALUES
(1, 'XXS', 'Extra extra small'),
(2, 'XS', 'Extra small'),
(3, 'S', 'Small'),
(4, 'M', 'Medium'),
(5, 'L', 'Large'),
(6, 'XL', 'Extra large'),
(7, 'XXL', 'Extra extra large'),
(8, 'U', 'One size fits all');

-- Products
INSERT INTO Products 
(prod_id, prod_name, cat_id, size_id, price, num_items, status_active, created_at)
VALUES
(50, 'Silk blouse', 102, 4, 16.50, 10, TRUE, '2025-01-01'),
(51, 'Crop top', 102, 1, 35.50, 5, TRUE, '2025-01-20'),
(52, 'Crossbody bag', 106, 8, 24.99, 0, FALSE, '2025-04-12'),
(53, 'Floral summer mid dress', 101, 6, 49.99, 3, TRUE, '2025-02-01'),
(54, 'Retro bikini', 107, 2, 24.99, 5, TRUE, '2025-03-11'),
(55, 'Cozy lounge set', 108, 5, 59.99, 0, FALSE, '2025-05-01'),
(56, 'Trench coat', 104, 8, 129.99, 5, TRUE, '2025-01-05'),
(57, 'Pleated skirt', 103, 3, 29.99, 2, TRUE, '2025-03-02'),
(58, 'Yoga leggings', 105, 4, 39.9, 7, TRUE, '2025-02-25'),
(59, 'High support bra', 105, 5, 39.9,8, TRUE, '2025-02-26'),
(60, 'Bucket hat', 106, 3, 15.99, 11, TRUE, '2025-02-27');

-- Checking the tables:

select * from categories;
select * from products;
select * from sizes;
-- -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SECTION B: USING THE DATABASE TO MAKE QUERIES
-- In this section we are going to use our database to make queries and get information

-- QUERY 1) Show only active products, their category and order them from lowest to highest price:

SELECT p.prod_name, c.cat_name, p.price
FROM Products as p
INNER JOIN Categories as c ON p.cat_id = c.cat_id
WHERE p.status_active = TRUE
ORDER BY p.price ASC;

-- QUERY 2) Show only inactive products and order them by price:

SELECT P.prod_id, P.prod_name, P.price
FROM products as P
WHERE P.status_active = False
ORDER by P.price;

-- QUERY 3) Show how many items per category we have, show also the product name and id:

SELECT C.cat_id, C.cat_name,
SUM(P.num_items) AS total_category_items
FROM Products as P 
INNER JOIN Categories AS C ON P.cat_id = C.cat_id 
GROUP BY C.cat_id, C.cat_name
ORDER BY cat_id ASC;

-- Query 4) Show sizes_id and label with no product registered in it:

SELECT S.size_id, S.size_label, S.size_description
FROM Sizes AS S  
LEFT JOIN Products AS P ON S.size_id = P.size_id
WHERE P.prod_id IS NULL;

-- Query 5) Show all category names and categories Id that exist in the products table:

SELECT DISTINCT C.cat_name, C.cat_id
FROM Products as P
INNER JOIN Categories as C on P.cat_id = C.cat_id
ORDER BY C.cat_id;

-- Query 6) Calculate the average price per category ID:

SELECT C.cat_id, C.cat_name, round(AVG(P.price), 2) as avg_price -- used round to set to two decimal places and ensure it's an accurate value as it is monetary information.
FROM Products as P
INNER JOIN Categories as C on P.cat_id = C.cat_id
GROUP BY C.cat_name, C.cat_id
ORDER BY avg_price ASC;

-- Query 7) Show a column with products from the accessories category on sale (e.g. 15% OFF):

SELECT prod_name, price as original_price,
round(price * 0.85, 2) as sale_price -- used round to ensure sale_price has an accurate value as it is a monetary information.
FROM Products
WHERE cat_id = 106
ORDER BY sale_price;

-- Query 8) Create a column for restocking needs based on the quantity of products in stock: 

SELECT prod_id, prod_name , num_items,
	CASE
		WHEN num_items = 0 THEN 'Urgent restock'
        WHEN num_items <= 5 THEN 'Low stock'
        ELSE 'Stock OK'
	END AS status_stock
FROM Products
ORDER BY 
	CASE
		WHEN num_items = 0 THEN 1
        WHEN num_items <= 5 THEN 2
        ELSE 3
	END ASC;

-- Query 9) Stored Procedure: Returns all products with inventory less than or equal to a given number:

DELIMITER //
CREATE PROCEDURE LowStockProd(IN stock_limit INT)
BEGIN
    SELECT prod_id, prod_name, num_items
    FROM Products
    WHERE num_items <= stock_limit
    ORDER BY num_items ASC;
	END//
DELIMITER ;

CALL LowStockProd(1); -- Input in brackets the number you want to check which items are in stock with a quantity equal to or greater than this number

-- Query 10) Remove discontinued products "Retro bikini"
SELECT * FROM Products; 

-- Set safe mode to temporarily Disabled in order to delete some data: 1= Activated, 0= Deactivated
SET sql_safe_updates=0;

DELETE FROM Products
WHERE prod_id = 54;

-- Set safe mode to temporarily Activated again: 1= Activated, 0= Deactivated
SET sql_safe_updates=1;




