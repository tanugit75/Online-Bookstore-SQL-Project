DROP TABLE IF EXISTS books;
CREATE TABLE Books(
	Book_ID SERIAL PRIMARY KEY,
	Title VARCHAR(150) NOT NULL,
	Author VARCHAR(50) NOT NULL,
	Genre VARCHAR(50), 
	Published_Year INT,
	Price NUMERIC(10,2),
	Stock INT
);

DROP TABLE IF EXISTS customers;
CREATE TABLE Customers(
	Customer_ID SERIAL PRIMARY KEY,
	Name VARCHAR(50) NOT NULL, 
	Email VARCHAR(100),
	Phone BIGINT NOT NULL, 
	City VARCHAR(100) NOT NULL, 
	Country VARCHAR(100) NOT NULL
);

DROP TABLE IF Exists orders;
CREATE TABLE Orders(
	Order_ID SERIAL PRIMARY KEY, 
	Customer_ID INT REFERENCES Customers(Customer_ID),
	Book_ID INT REFERENCES Books(Book_ID),
	Order_Date DATE NOT NULL,
	Quantity INT NOT NULL,
	Total_Amount NUMERIC(10,2)
);

SELECT * FROM books;
SELECT * FROM customers;
SELECT * FROM orders;

COPY books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock)
FROM 'C:\Users\User\Downloads\ST - SQL ALL PRACTICE FILES SD61\ST - SQL ALL PRACTICE FILES-2\All Excel Practice Files\Books.csv'
DELIMITER ','
CSV HEADER;

COPY customers(Customer_ID, Name, Email, Phone, City, Country)
FROM 'C:\Users\User\Downloads\ST - SQL ALL PRACTICE FILES SD61\ST - SQL ALL PRACTICE FILES-2\All Excel Practice Files\Customers.csv'
DELIMITER ','
CSV HEADER;

COPY orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount)
FROM 'C:\Users\User\Downloads\ST - SQL ALL PRACTICE FILES SD61\ST - SQL ALL PRACTICE FILES-2\All Excel Practice Files\Orders.csv'
DELIMITER ','
CSV HEADER;

--BASIC QUERIES

--1) Retrieve all books in the "Fiction" genre
SELECT * FROM books WHERE genre = 'Fiction';
--2) Find books published after the year 1950
SELECT * FROM books WHERE published_year > 1950;
--3) List all customers from the Canada
SELECT * FROM customers WHERE country = 'Canada';
--4) Show orders placed in November 2023
SELECT * FROM orders WHERE order_date BETWEEN '2023-11-01' AND '2023-11-30';
--5) Retrieve the total stock of books available
SELECT SUM(stock) AS total_stock FROM books;
--6) Find the details of the most expensive book
SELECT * FROM books WHERE price IN (SELECT MAX(price) FROM books);
--7) Show all customers who ordered more than 1 quantity of a book
SELECT c.name, o.quantity FROM customers c, orders o WHERE o.quantity > 1 AND c.customer_id = o.customer_id;
--8) Retrieve all orders where the total amount exceeds $20
SELECT * FROM orders WHERE total_amount > 20;
--9) List all genres available in the Books table
SELECT DISTINCT(genre) FROM books;
--10) Find the book with the lowest stock
SELECT * FROM books WHERE stock IN (SELECT MIN(stock) FROM books);
--11) Calculate the total revenue generated from all orders
SELECT SUM(total_amount) AS total_revenue FROM orders;

--ADVANCE QUERIES

--1) Retrieve the total number of books sold for each genre
SELECT b.genre, SUM(o.quantity) AS total_books_sold FROM orders o JOIN books b ON b.book_id = o.book_id
GROUP BY b.genre;
--2) Find the average price of books in the "Fantasy" genre
SELECT genre, AVG(price) AS average_price FROM books WHERE genre = 'Fantasy' GROUP BY genre;
--3) List customers who have placed at least 2 orders
SELECT c.customer_id, c.name, COUNT(o.order_id) AS total_orders FROM customers c JOIN orders o ON c.customer_id = o.customer_id GROUP BY c.customer_id, c.name HAVING COUNT(o.order_id)>=2;
--4) Find the most frequently ordered book
SELECT b.book_id, b.title, COUNT(o.quantity) AS total_orders FROM books b JOIN orders o ON b.book_id = o.book_id  GROUP BY b.book_id, b.title ORDER BY COUNT(o.quantity) DESC LIMIT 1;
--5) Show the top 3 most expensive books of 'Fantasy' Genre 
SELECT book_id, title, genre, price FROM books WHERE genre = 'Fantasy' ORDER BY price DESC LIMIT 3;
--6) Retrieve the total quantity of books sold by each author
SELECT b.author, SUM(o.quantity) AS total_quantity_sold FROM books b JOIN orders o ON b.book_id = o.book_id GROUP BY b.author ORDER BY total_quantity_sold DESC;
--7) List the cities where customers who spent over $30 are located
SELECT DISTINCT c.city, SUM(o.total_amount) FROM customers c JOIN orders o ON c.customer_id = o.customer_id GROUP BY c.customer_id, c.city HAVING SUM(o.total_amount)>30 ORDER BY c.city;
--8) Find the customer who spent the most on orders
SELECT c.customer_id, c.name, SUM(o.total_amount) FROM customers c JOIN orders o ON c.customer_id = o.customer_id GROUP BY c.customer_id ORDER BY SUM(o.total_amount) DESC LIMIT 1;
--9) Calculate the stock remaining after fulfilling all orders
SELECT b.book_id, b.title, b.author, b.stock - COALESCE(SUM(o.quantity),0) AS remaining_stock FROM books b LEFT JOIN orders o ON b.book_id = o.book_id GROUP BY b.book_id, b.title, b.author, b.stock ORDER BY remaining_stock;
