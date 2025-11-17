------------------------------------------------------------------
-- CORRECTED: HOTEL MANAGEMENT SYSTEM DATABASE (NO UNIQUE EMAIL)
-- Single-block SQLite script
------------------------------------------------------------------

PRAGMA foreign_keys = ON;

-- Drop old tables if present
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Rooms;
DROP TABLE IF EXISTS Guests;

-- Create Guests table (email is NOT UNIQUE so duplicates allowed)
CREATE TABLE Guests (
    guest_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    gender TEXT CHECK (gender IN ('Male','Female','Other')),
    email TEXT,
    membership_level TEXT CHECK (membership_level IN ('Bronze','Silver','Gold','Platinum')),
    birth_year INTEGER CHECK (birth_year BETWEEN 1950 AND 2010),
    total_spent REAL DEFAULT 0.0
);

-- Rooms table
CREATE TABLE Rooms (
    room_id INTEGER PRIMARY KEY,
    room_type TEXT CHECK (room_type IN ('Single','Double','Suite')),
    floor INTEGER CHECK (floor BETWEEN 1 AND 10),
    price_per_night REAL NOT NULL CHECK (price_per_night > 0),
    status TEXT CHECK (status IN ('Available','Occupied','Maintenance'))
);

-- Bookings table
CREATE TABLE Bookings (
    booking_id INTEGER PRIMARY KEY AUTOINCREMENT,
    guest_id INTEGER,
    room_id INTEGER,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    num_nights INTEGER CHECK (num_nights > 0),
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

-- Payments table
CREATE TABLE Payments (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    booking_id INTEGER,
    amount_paid REAL CHECK(amount_paid >= 0),
    payment_method TEXT CHECK (payment_method IN ('Cash','Card','Online')),
    payment_date DATE,
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
);

-- Insert 50 Rooms
WITH RECURSIVE r(i) AS (
  SELECT 1 UNION ALL SELECT i+1 FROM r WHERE i < 50
)
INSERT INTO Rooms (room_id, room_type, floor, price_per_night, status)
SELECT
  i,
  CASE WHEN i % 3 = 0 THEN 'Suite'
       WHEN i % 3 = 1 THEN 'Single'
       ELSE 'Double' END,
  (i % 10) + 1,
  CASE WHEN i % 3 = 0 THEN 180
       WHEN i % 3 = 1 THEN 80
       ELSE 120 END,
  CASE WHEN i % 7 = 0 THEN 'Maintenance'
       WHEN i % 5 = 0 THEN 'Occupied'
       ELSE 'Available' END
FROM r;

-- Insert 1000 Guests (with some NULL emails)
WITH RECURSIVE g(n) AS (
  SELECT 1 UNION ALL SELECT n+1 FROM g WHERE n < 1000
)
INSERT INTO Guests (guest_id, full_name, gender, email, membership_level, birth_year, total_spent)
SELECT
  n,
  'Guest_' || n,
  CASE n % 3 WHEN 0 THEN 'Male' WHEN 1 THEN 'Female' ELSE 'Other' END,
  CASE WHEN n % 50 = 0 THEN NULL ELSE 'guest' || n || '@hotel.com' END,
  CASE n % 4 WHEN 0 THEN 'Bronze' WHEN 1 THEN 'Silver' WHEN 2 THEN 'Gold' ELSE 'Platinum' END,
  1950 + (n % 60),
  ROUND((n % 200) * 5.7, 2)
FROM g;

-- Introduce deliberate duplicate emails for realism (allowed now)
UPDATE Guests SET email = 'duplicate@mail.com' WHERE guest_id IN (10, 20);

-- Insert 2000 Bookings (assigning existing guests and rooms)
WITH RECURSIVE b(n) AS (
  SELECT 1 UNION ALL SELECT n+1 FROM b WHERE n < 2000
)
INSERT INTO Bookings (guest_id, room_id, check_in, check_out, num_nights)
SELECT
  (n % 1000) + 1,
  (n % 50) + 1,
  DATE('2023-01-01', '+' || (n % 365) || ' day'),
  DATE('2023-01-01', '+' || ((n % 365) + (n % 10 + 1)) || ' day'),
  (n % 10) + 1
FROM b;

-- Insert 2000 Payments (one for each booking id 1..2000)
WITH RECURSIVE p(n) AS (
  SELECT 1 UNION ALL SELECT n+1 FROM p WHERE n < 2000
)
INSERT INTO Payments (booking_id, amount_paid, payment_method, payment_date)
SELECT
  n,
  (n % 10 + 1) * 50,
  CASE n % 3 WHEN 0 THEN 'Cash' WHEN 1 THEN 'Card' ELSE 'Online' END,
  DATE('2023-01-01', '+' || (n % 365) || ' day')
FROM p;

-- Final status message
SELECT 'DATABASE SUCCESSFULLY CREATED (corrected: email NOT UNIQUE)' AS status;
