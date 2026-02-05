# SQL Product Management Database

This project is part of the Data Science & Machine Learning/AI course by Code First Girls.

Assignment 2 – SQL Database.

## Creative Scenario: Clothing Store Database

I developed a database (clothing_store_database.sql) to help a women’s clothing store organize its products, categories, and sizes, making it easy to find and manage each item. The database includes three tables: Categories (types of clothing), Sizes (available sizes), and Products (including price, category, size, and active status).

Each product is linked to a specific category and size, which prevents data duplication and makes catalog management easier. With this database, it is possible to list all active products by category or size, calculate the average price per category, count how many active products exist in each category, and update prices for promotions.

###  <u>Database Overview</u>
The database includes the following main tables:
- Categories: Defines clothing categories such as Dresses, Tops, Bottoms, Outerwear, etc.
- Sizes: Stores standardized clothing sizes (XS, S, M, L, XL, etc.)
- Products: Stores details for each clothing item, including name, category, size, stock quantity, price, and status.

### <u>Relationships</u>
Each table has its own primary key, and we have Foreign keys connect related data:
- Products & Categories: Each product belongs to one category.
- Products & Sizes: Each product has one defined size.

    ``` FOREIGN KEY (cat_id) REFERENCES Categories(cat_id)```
    ```FOREIGN KEY (size_id) REFERENCES Sizes(size_id) ```

### <u>Queries Example</u>

#### Inner Join
Show how many items per category we have, show also the product name and id:

```
SELECT C.cat_id, C.cat_name,
SUM(P.num_items) AS total_category_items
FROM Products as P 
INNER JOIN Categories AS C ON P.cat_id = C.cat_id 
GROUP BY C.cat_id, C.cat_name
ORDER BY cat_id ASC;
```
#### Stored Procedure: LowStockProd
A stored procedure that returns all products with inventory less than or equal to a given number:
```
DELIMITER //
CREATE PROCEDURE LowStockProd(IN stock_limit INT)
BEGIN
    SELECT prod_id, prod_name, num_items
    FROM Products
    WHERE num_items <= stock_limit
    ORDER BY num_items ASC;
	END//
DELIMITER ;
```
Exemple usage:
```
CALL LowStockProd(1);
```
Returns all products that has a stock below or equal 1.

### <u>Useful in-built and aggregate functions </u>
In this project, some in built and aggregate functions and constraints were used to ensure data accuracy, automate calculations, and improve readability:

- ROUND(): In-built function Used to format monetary values to two decimal places for clarity.
- CURRENT_DATE: In-built function to automatically sets the current date when inserting a new product.
- SUM(): Aggregate function to add up the total quantity of items per category.
- AVG(): Aggregate function to Calculate the average price for each category.






