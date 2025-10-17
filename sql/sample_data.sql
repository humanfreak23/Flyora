USE travel_planner;

-- Currency rates (to USD) - simplified
REPLACE INTO currency_rates(code, rate_to_usd) VALUES
 ('USD',1.0),('EUR',1.08),('JPY',0.0065),('INR',0.012),('GBP',1.27);

-- Travelers
INSERT INTO travelers (full_name, email, phone) VALUES
 ('Alice Johnson','alice@example.com','+1-202-555-0101'),
 ('Bob Singh','bob@example.com','+91-98765-43210'),
 ('Charlie Kim','charlie@example.com','+82-10-1234-5678');

-- Trips
INSERT INTO trips (trip_name, description, origin, destination, start_date, end_date, base_currency, budget_total) VALUES
 ('Tokyo Adventure','7-day exploration of Tokyo','SFO','Tokyo', '2025-03-10','2025-03-17','USD', 6000.00),
 ('NYC Weekend','City break in NYC','Boston','New York', '2025-05-23','2025-05-26','USD', 2000.00);

-- Trip members
INSERT INTO trip_members (trip_id, traveler_id, role) VALUES
 (1,1,'organizer'),(1,2,'member'),(1,3,'member'),
 (2,1,'member'),(2,2,'organizer');

-- Itinerary segments for Tokyo
INSERT INTO itinerary_segments (trip_id, segment_type, title, start_time, end_time, location_from, location_to, provider, confirmation_code, cost_amount, cost_currency, notes) VALUES
 (1,'flight','SFO → HND', '2025-03-10 08:00:00','2025-03-11 13:00:00','SFO','HND','United','UA837', 1200,'USD','Overnight flight'),
 (1,'hotel','Hotel Check-in','2025-03-11 15:00:00','2025-03-17 11:00:00','Tokyo','Tokyo','Park Hotel','CONF123', 900,'USD','6 nights'),
 (1,'activity','TeamLab Planets','2025-03-12 10:00:00','2025-03-12 12:00:00','Tokyo','Tokyo','TeamLab','TL-555', 90,'USD','Art museum'),
 (1,'train','Tokyo → Nikko','2025-03-14 09:00:00','2025-03-14 11:00:00','Tokyo','Nikko','JR','JR-881', 60,'USD','Day trip');

-- Itinerary segments for NYC
INSERT INTO itinerary_segments (trip_id, segment_type, title, start_time, end_time, location_from, location_to, provider, confirmation_code, cost_amount, cost_currency, notes) VALUES
 (2,'train','Boston → NYC','2025-05-23 07:30:00','2025-05-23 11:15:00','Boston','New York','Amtrak','AM-77', 140,'USD','Acela'),
 (2,'hotel','Hotel Midtown','2025-05-23 15:00:00','2025-05-26 11:00:00','New York','New York','Hilton','HIL-999', 600,'USD','3 nights'),
 (2,'activity','Broadway Show','2025-05-24 19:00:00','2025-05-24 22:00:00','New York','New York','TKTS','TK-22', 300,'USD','Evening show');

-- Expenses for Tokyo (trip_id=1)
-- Dinner sushi (split among 3)
INSERT INTO expenses (trip_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method, notes)
VALUES (1,'food',150.00,'USD','2025-03-11',1,'Sushi Zanmai','card','Welcome dinner');
SET @exp1 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp1,1,50.00,NULL, FALSE),
 (@exp1,2,50.00,NULL, FALSE),
 (@exp1,3,50.00,NULL, FALSE);

-- TeamLab tickets (activity) for 3, paid by Bob
INSERT INTO expenses (trip_id, segment_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)
VALUES (1,3,'activities',270.00,'USD','2025-03-12',2,'TeamLab','card');
SET @exp2 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp2,1,90.00,NULL, FALSE),
 (@exp2,2,90.00,NULL, FALSE),
 (@exp2,3,90.00,NULL, FALSE);

-- Hotel payment (lodging) paid by Alice, split 60/20/20
INSERT INTO expenses (trip_id, segment_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)
VALUES (1,2,'lodging',900.00,'USD','2025-03-11',1,'Park Hotel','card');
SET @exp3 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp3,1,540.00,60.00, FALSE),
 (@exp3,2,180.00,20.00, FALSE),
 (@exp3,3,180.00,20.00, FALSE);

-- Suica transit top-up
INSERT INTO expenses (trip_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)
VALUES (1,'transport',60.00,'USD','2025-03-12',3,'JR East','cash');
SET @exp4 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp4,1,20.00,NULL, FALSE),
 (@exp4,2,20.00,NULL, FALSE),
 (@exp4,3,20.00,NULL, FALSE);

-- NYC trip expenses (trip_id=2)
INSERT INTO expenses (trip_id, segment_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)
VALUES (2,5,'transport',140.00,'USD','2025-05-23',2,'Amtrak','card');
SET @exp5 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp5,1,70.00,NULL, FALSE),
 (@exp5,2,70.00,NULL, FALSE);

INSERT INTO expenses (trip_id, segment_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)
VALUES (2,6,'lodging',600.00,'USD','2025-05-23',1,'Hilton','card');
SET @exp6 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp6,1,300.00,NULL, FALSE),
 (@exp6,2,300.00,NULL, FALSE);

INSERT INTO expenses (trip_id, category, amount, currency, expense_date, paid_by_id, merchant, payment_method)
VALUES (2,'food',120.00,'USD','2025-05-24',2,'Katz Deli','card');
SET @exp7 = LAST_INSERT_ID();
INSERT INTO expense_splits VALUES
 (@exp7,1,60.00,NULL, FALSE),
 (@exp7,2,60.00,NULL, FALSE);
