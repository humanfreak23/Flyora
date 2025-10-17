-- Travel Itinerary and Expense Organizer - Schema (MySQL 8)
DROP DATABASE IF EXISTS travel_planner;
CREATE DATABASE travel_planner CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE travel_planner;

-- Reference: Currencies (optional, for validation)
CREATE TABLE currencies (
  code CHAR(3) PRIMARY KEY,
  name VARCHAR(64) NOT NULL
);
INSERT INTO currencies (code, name) VALUES
 ('USD','US Dollar'),('EUR','Euro'),('JPY','Japanese Yen'),('INR','Indian Rupee'),('GBP','British Pound');

-- Travelers (people who go on trips)
CREATE TABLE travelers (
  traveler_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(120) UNIQUE,
  phone VARCHAR(30),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trips
CREATE TABLE trips (
  trip_id INT AUTO_INCREMENT PRIMARY KEY,
  trip_name VARCHAR(150) NOT NULL,
  description TEXT,
  origin VARCHAR(120),
  destination VARCHAR(120),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  base_currency CHAR(3) NOT NULL DEFAULT 'USD',
  budget_total DECIMAL(12,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_trip_currency FOREIGN KEY (base_currency) REFERENCES currencies(code)
);

-- Trip membership (many-to-many travelers<->trips)
CREATE TABLE trip_members (
  trip_id INT NOT NULL,
  traveler_id INT NOT NULL,
  role ENUM('organizer','member') DEFAULT 'member',
  PRIMARY KEY (trip_id, traveler_id),
  CONSTRAINT fk_tm_trip FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE,
  CONSTRAINT fk_tm_trav FOREIGN KEY (traveler_id) REFERENCES travelers(traveler_id) ON DELETE CASCADE
);

-- Itinerary segments
CREATE TABLE itinerary_segments (
  segment_id INT AUTO_INCREMENT PRIMARY KEY,
  trip_id INT NOT NULL,
  segment_type ENUM('flight','train','bus','car','hotel','activity','other') NOT NULL,
  title VARCHAR(150) NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME,
  location_from VARCHAR(150),
  location_to VARCHAR(150),
  provider VARCHAR(150),
  confirmation_code VARCHAR(80),
  cost_amount DECIMAL(12,2) DEFAULT 0,
  cost_currency CHAR(3) DEFAULT 'USD',
  notes TEXT,
  CONSTRAINT fk_seg_trip FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE,
  CONSTRAINT fk_seg_currency FOREIGN KEY (cost_currency) REFERENCES currencies(code)
);
CREATE INDEX idx_segments_trip_time ON itinerary_segments(trip_id, start_time);

-- Expenses
CREATE TABLE expenses (
  expense_id INT AUTO_INCREMENT PRIMARY KEY,
  trip_id INT NOT NULL,
  segment_id INT NULL,
  category ENUM('transport','lodging','food','activities','shopping','fees','misc') NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'USD',
  expense_date DATE NOT NULL,
  paid_by_id INT NOT NULL,
  merchant VARCHAR(150),
  payment_method ENUM('cash','card','transfer','wallet') DEFAULT 'card',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_exp_trip FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE,
  CONSTRAINT fk_exp_segment FOREIGN KEY (segment_id) REFERENCES itinerary_segments(segment_id) ON DELETE SET NULL,
  CONSTRAINT fk_exp_currency FOREIGN KEY (currency) REFERENCES currencies(code),
  CONSTRAINT fk_exp_paid_by FOREIGN KEY (paid_by_id) REFERENCES travelers(traveler_id)
);
CREATE INDEX idx_exp_trip_date ON expenses(trip_id, expense_date);

-- Expense splits: who owes what for an expense
CREATE TABLE expense_splits (
  expense_id INT NOT NULL,
  traveler_id INT NOT NULL,
  share_amount DECIMAL(12,2) NOT NULL,
  share_percent DECIMAL(6,2) NULL,
  is_settled BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (expense_id, traveler_id),
  CONSTRAINT fk_split_expense FOREIGN KEY (expense_id) REFERENCES expenses(expense_id) ON DELETE CASCADE,
  CONSTRAINT fk_split_trav FOREIGN KEY (traveler_id) REFERENCES travelers(traveler_id) ON DELETE CASCADE
);

-- Exchange rates to USD (optional utility)
CREATE TABLE currency_rates (
  code CHAR(3) PRIMARY KEY,
  rate_to_usd DECIMAL(18,8) NOT NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_rate_currency FOREIGN KEY (code) REFERENCES currencies(code)
);

-- Helpful views
CREATE OR REPLACE VIEW v_trip_expense_totals AS
SELECT t.trip_id, t.trip_name,
       SUM(e.amount) AS total_spent,
       t.budget_total,
       (t.budget_total - IFNULL(SUM(e.amount),0)) AS budget_remaining
FROM trips t
LEFT JOIN expenses e ON e.trip_id = t.trip_id
GROUP BY t.trip_id, t.trip_name, t.budget_total;

CREATE OR REPLACE VIEW v_traveler_balances AS
SELECT tm.trip_id,
       tm.traveler_id,
       tr.full_name,
       IFNULL(SUM(CASE WHEN e.paid_by_id = tm.traveler_id THEN e.amount ELSE 0 END),0) AS paid_amount,
       IFNULL(SUM(es.share_amount),0) AS owed_amount,
       IFNULL(SUM(CASE WHEN e.paid_by_id = tm.traveler_id THEN e.amount ELSE 0 END),0) - IFNULL(SUM(es.share_amount),0) AS net_balance
FROM trip_members tm
JOIN travelers tr ON tr.traveler_id = tm.traveler_id
LEFT JOIN expenses e ON e.trip_id = tm.trip_id
LEFT JOIN expense_splits es ON es.expense_id = e.expense_id AND es.traveler_id = tm.traveler_id
GROUP BY tm.trip_id, tm.traveler_id, tr.full_name;