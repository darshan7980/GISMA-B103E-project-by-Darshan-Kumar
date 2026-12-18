-- Parcel Delivery Management System |

-- A START | Create and populate the database
CREATE DATABASE ParcelDeliveryDB_v2 CHARACTER SET utf8mb4;
USE ParcelDeliveryDB_v2;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(40) NOT NULL,
    last_name VARCHAR(40) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(25) NOT NULL,
    street_address VARCHAR(100) NOT NULL,
    postal_code CHAR(5) NOT NULL,
    city VARCHAR(50) NOT NULL
);

CREATE TABLE Drivers (
    driver_id INT PRIMARY KEY,
    first_name VARCHAR(40) NOT NULL,
    last_name VARCHAR(40) NOT NULL,
    phone VARCHAR(25) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    hire_date DATE NOT NULL,
    employee_code VARCHAR(12) NOT NULL UNIQUE
);

CREATE TABLE Vehicles (
    vehicle_id INT PRIMARY KEY,
    fleet_code VARCHAR(12) NOT NULL UNIQUE,
    vehicle_type VARCHAR(30) NOT NULL,
    model_name VARCHAR(40) NOT NULL,
    capacity_kg INT NOT NULL CHECK (capacity_kg > 0),
    in_service_since DATE NOT NULL
);

-- One route per driver and vehicle per day in this example.
CREATE TABLE Routes (
    route_id INT PRIMARY KEY,
    area VARCHAR(60) NOT NULL,
    route_date DATE NOT NULL,
    start_time TIME NOT NULL,
    driver_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    FOREIGN KEY (driver_id) REFERENCES Drivers(driver_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id),
    UNIQUE (driver_id, route_date),
    UNIQUE (vehicle_id, route_date)
);

-- The customer is the recipient. The label keeps the destination as it was at dispatch.
CREATE TABLE Parcels (
    parcel_id INT PRIMARY KEY,
    tracking_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    delivery_address VARCHAR(120) NOT NULL,
    dispatch_date DATE NOT NULL,
    service_type VARCHAR(12) NOT NULL CHECK (service_type IN ('Standard','Express')),
    weight_kg DECIMAL(6,2) NOT NULL CHECK (weight_kg > 0),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- A parcel can travel on a different route on its next attempt.
CREATE TABLE Delivery_Attempts (
    attempt_id INT PRIMARY KEY,
    parcel_id INT NOT NULL,
    route_id INT NOT NULL,
    attempt_time TIME NOT NULL,
    outcome VARCHAR(15) NOT NULL CHECK (outcome IN ('Delivered','Failed')),
    failure_reason VARCHAR(100),
    FOREIGN KEY (parcel_id) REFERENCES Parcels(parcel_id),
    FOREIGN KEY (route_id) REFERENCES Routes(route_id),
    UNIQUE (parcel_id, route_id),
    CHECK ((outcome = 'Delivered' AND failure_reason IS NULL)
        OR (outcome = 'Failed' AND failure_reason IS NOT NULL))
);

-- Supports searches for failed attempts by outcome and route.
CREATE INDEX idx_outcome_route ON Delivery_Attempts (outcome, route_id);

INSERT INTO Customers
(customer_id, first_name, last_name, email, phone, street_address, postal_code, city)
VALUES
(1,'Lea','Weber','lea@example.com','030-000001','Birkenweg 4','10365','Berlin'),
(2,'Arun','Singh','arun@example.com','030-000002','Parkweg 8','10367','Berlin'),
(3,'Mia','Klein','mia@example.com','030-000003','Marktweg 6','10115','Berlin'),
(4,'Omar','Ali','omar@example.com','030-000004','Lindenweg 1','10117','Berlin'),
(5,'Eva','Becker','eva@example.com','030-000005','Seeweg 3','13187','Berlin'),
(6,'Ben','Fischer','ben@example.com','030-000006','Feldweg 9','13189','Berlin');

INSERT INTO Drivers
(driver_id, first_name, last_name, phone, email, hire_date, employee_code)
VALUES
(1,'Jonas','Wolf','030-000011','jonas@example.com','2024-06-01','D01'),
(2,'Sara','Khan','030-000012','sara@example.com','2023-08-15','D02'),
(3,'Max','Braun','030-000013','max@example.com','2025-03-10','D03');

INSERT INTO Vehicles
(vehicle_id, fleet_code, vehicle_type, model_name, capacity_kg, in_service_since)
VALUES
(1,'B01','Cargo bike','City 100',100,'2025-02-01'),
(2,'V01','Van','Transit 900',900,'2024-01-15'),
(3,'B02','Cargo bike','City 120',120,'2025-04-10');

INSERT INTO Routes (route_id, area, route_date, start_time, driver_id, vehicle_id)
VALUES
(1,'Lichtenberg','2026-12-01','08:00',1,1),
(2,'Mitte','2026-12-01','08:30',2,2),
(3,'Pankow','2026-12-01','08:15',3,3),
(4,'Lichtenberg','2026-12-02','09:00',2,1);

INSERT INTO Parcels
(parcel_id, tracking_number, customer_id, delivery_address, dispatch_date, service_type, weight_kg)
VALUES
(1,'BER001',1,'Birkenweg 4, 10365 Berlin','2026-12-01','Express',1.50),
(2,'BER002',2,'Parkweg 8, 10367 Berlin','2026-12-01','Standard',2.50),
(3,'BER003',1,'Birkenweg 4, 10365 Berlin','2026-12-01','Standard',0.50),
(4,'BER004',2,'Parkweg 8, 10367 Berlin','2026-12-01','Standard',3.50),
(5,'BER005',3,'Marktweg 6, 10115 Berlin','2026-12-01','Express',5.00),
(6,'BER006',4,'Lindenweg 1, 10117 Berlin','2026-12-01','Standard',7.00),
(7,'BER007',3,'Marktweg 6, 10115 Berlin','2026-12-01','Standard',3.00),
(8,'BER008',5,'Seeweg 3, 13187 Berlin','2026-12-01','Express',1.00),
(9,'BER009',6,'Feldweg 9, 13189 Berlin','2026-12-01','Standard',2.00),
(10,'BER010',5,'Seeweg 3, 13187 Berlin','2026-12-01','Standard',3.00);

INSERT INTO Delivery_Attempts
(attempt_id, parcel_id, route_id, attempt_time, outcome, failure_reason) VALUES
(1,1,1,'09:10','Delivered',NULL),
(2,2,1,'09:30','Failed','Recipient absent'),
(3,3,1,'09:45','Delivered',NULL),
(4,4,1,'10:10','Failed','Building locked'),
(5,5,2,'10:00','Delivered',NULL),
(6,6,2,'10:25','Delivered',NULL),
(7,7,2,'11:00','Delivered',NULL),
(8,8,3,'09:15','Delivered',NULL),
(9,9,3,'10:20','Failed','Address incomplete'),
(10,10,3,'11:30','Delivered',NULL),
(11,2,4,'10:40','Delivered',NULL),
(12,4,4,'11:10','Delivered',NULL);

-- Screenshot 01 | Six customers with eight columns
SELECT * FROM Customers ORDER BY customer_id;
-- A END

-- B | Run each block separately. Only the test customer changes.
-- B1 | Register and read a temporary customer
USE ParcelDeliveryDB_v2;
INSERT INTO Customers
(customer_id, first_name, last_name, email, phone, street_address, postal_code, city)
VALUES (99,'Darshan','Kumar','test@example.com','030-000099','Testweg 1','10115','Berlin');
SELECT * FROM Customers WHERE customer_id = 99;

-- B2 | Correct the contact number
UPDATE Customers SET phone = '030-000100' WHERE customer_id = 99;
SELECT * FROM Customers WHERE customer_id = 99;

-- B3 | Remove the test record and confirm zero matches
DELETE FROM Customers WHERE customer_id = 99;
SELECT COUNT(*) AS remaining_test_records FROM Customers WHERE customer_id = 99;

-- C | Seven reports. Run one SELECT at a time.
USE ParcelDeliveryDB_v2;

-- Q1 | Who should receive each parcel?
SELECT p.tracking_number, c.first_name, c.last_name, p.delivery_address
FROM Parcels p JOIN Customers c ON p.customer_id = c.customer_id
ORDER BY p.parcel_id;

-- Q2 | Which driver and vehicle covered each route?
SELECT r.route_date, r.area, d.first_name, d.last_name, v.fleet_code, v.vehicle_type
FROM Routes r JOIN Drivers d ON r.driver_id = d.driver_id
JOIN Vehicles v ON r.vehicle_id = v.vehicle_id
ORDER BY r.route_date, r.route_id;

-- Q3 | Which parcels were delivered and when?
SELECT p.tracking_number, r.route_date, a.attempt_time
FROM Delivery_Attempts a JOIN Parcels p ON a.parcel_id = p.parcel_id
JOIN Routes r ON a.route_id = r.route_id
WHERE a.outcome = 'Delivered'
ORDER BY r.route_date, a.attempt_time;

-- Q4 | Count distinct parcels delivered by each driver, including zero
SELECT d.first_name, d.last_name, COUNT(DISTINCT a.parcel_id) AS delivered
FROM Drivers d LEFT JOIN Routes r ON d.driver_id = r.driver_id
LEFT JOIN Delivery_Attempts a ON r.route_id = a.route_id AND a.outcome = 'Delivered'
GROUP BY d.driver_id, d.first_name, d.last_name
ORDER BY delivered DESC, d.first_name, d.last_name;

-- Q5 | Average weight of parcels attempted on each route
SELECT r.route_id, r.area, r.route_date, ROUND(AVG(p.weight_kg),2) AS average_kg
FROM Routes r JOIN Delivery_Attempts a ON r.route_id = a.route_id
JOIN Parcels p ON a.parcel_id = p.parcel_id
GROUP BY r.route_id, r.area, r.route_date
ORDER BY r.route_id;

-- Q6 | Failed attempts, including parcels delivered on a later date
SELECT p.tracking_number, r.route_date, a.attempt_time, a.failure_reason
FROM Delivery_Attempts a JOIN Parcels p ON a.parcel_id = p.parcel_id
JOIN Routes r ON a.route_id = r.route_id
WHERE a.outcome = 'Failed'
ORDER BY r.route_date, a.attempt_time;

-- Q7 | Which drivers delivered more than two parcels across both days?
SELECT d.first_name, d.last_name, COUNT(DISTINCT a.parcel_id) AS delivered
FROM Drivers d JOIN Routes r ON d.driver_id = r.driver_id
JOIN Delivery_Attempts a ON r.route_id = a.route_id
WHERE a.outcome = 'Delivered'
GROUP BY d.driver_id, d.first_name, d.last_name
HAVING COUNT(DISTINCT a.parcel_id) > 2
ORDER BY delivered DESC;

SHOW CREATE TABLE Parcels;
SHOW INDEX FROM Delivery_Attempts;
