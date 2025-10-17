-- Named queries for Travel Planner, use as reference and in the app.

-- name: total_expenses_by_trip
SELECT t.trip_id, t.trip_name, SUM(e.amount) AS total_spent
FROM trips t
LEFT JOIN expenses e ON e.trip_id = t.trip_id
GROUP BY t.trip_id, t.trip_name
ORDER BY total_spent DESC;

-- name: expenses_by_category_for_trip
SELECT e.category, SUM(e.amount) AS total_amount
FROM expenses e
WHERE e.trip_id = :trip_id
GROUP BY e.category
ORDER BY total_amount DESC;

-- name: average_daily_spend_per_trip
SELECT t.trip_id, t.trip_name,
       ROUND(SUM(e.amount) / (DATEDIFF(t.end_date, t.start_date) + 1), 2) AS avg_daily_spend
FROM trips t
LEFT JOIN expenses e ON e.trip_id = t.trip_id
GROUP BY t.trip_id, t.trip_name, t.start_date, t.end_date
ORDER BY avg_daily_spend DESC;

-- name: top_merchants
SELECT merchant, SUM(amount) AS total_spent, COUNT(*) AS num_purchases
FROM expenses
WHERE merchant IS NOT NULL AND merchant <> ''
GROUP BY merchant
ORDER BY total_spent DESC
LIMIT 5;

-- name: traveler_balances_for_trip
SELECT v.trip_id, v.traveler_id, v.full_name, v.paid_amount, v.owed_amount, v.net_balance
FROM v_traveler_balances v
WHERE v.trip_id = :trip_id
ORDER BY v.full_name;

-- name: upcoming_itinerary
SELECT i.trip_id, t.trip_name, i.segment_type, i.title, i.start_time, i.end_time, i.location_from, i.location_to
FROM itinerary_segments i
JOIN trips t ON t.trip_id = i.trip_id
WHERE i.start_time >= NOW()
ORDER BY i.start_time ASC
LIMIT 20;

-- name: longest_segment_by_trip
SELECT i.trip_id, t.trip_name, i.segment_id, i.title,
       TIMESTAMPDIFF(MINUTE, i.start_time, i.end_time) AS minutes
FROM itinerary_segments i
JOIN trips t ON t.trip_id = i.trip_id
WHERE i.end_time IS NOT NULL
QUALIFY ROW_NUMBER() OVER (PARTITION BY i.trip_id ORDER BY TIMESTAMPDIFF(MINUTE, i.start_time, i.end_time) DESC) = 1;

-- MySQL lacks QUALIFY; below is MySQL-compatible version
-- name: longest_segment_by_trip_mysql
SELECT x.trip_id, x.trip_name, x.segment_id, x.title, x.minutes
FROM (
  SELECT i.trip_id, t.trip_name, i.segment_id, i.title,
         TIMESTAMPDIFF(MINUTE, i.start_time, i.end_time) AS minutes,
         ROW_NUMBER() OVER (PARTITION BY i.trip_id ORDER BY TIMESTAMPDIFF(MINUTE, i.start_time, i.end_time) DESC) AS rn
  FROM itinerary_segments i
  JOIN trips t ON t.trip_id = i.trip_id
  WHERE i.end_time IS NOT NULL
) x
WHERE x.rn = 1;

-- name: budget_vs_actual
SELECT t.trip_id, t.trip_name, t.budget_total, IFNULL(SUM(e.amount),0) AS total_spent,
       (t.budget_total - IFNULL(SUM(e.amount),0)) AS remaining
FROM trips t
LEFT JOIN expenses e ON e.trip_id = t.trip_id
GROUP BY t.trip_id, t.trip_name, t.budget_total
ORDER BY remaining ASC;

-- name: payment_method_breakdown
SELECT payment_method, COUNT(*) AS cnt, SUM(amount) AS total
FROM expenses
GROUP BY payment_method
ORDER BY total DESC;

-- name: traveler_category_spend
SELECT tm.trip_id, t.trip_name, tr.full_name, e.category, SUM(es.share_amount) AS traveler_spend
FROM trip_members tm
JOIN travelers tr ON tr.traveler_id = tm.traveler_id
JOIN trips t ON t.trip_id = tm.trip_id
JOIN expenses e ON e.trip_id = tm.trip_id
JOIN expense_splits es ON es.expense_id = e.expense_id AND es.traveler_id = tm.traveler_id
GROUP BY tm.trip_id, t.trip_name, tr.full_name, e.category
ORDER BY tm.trip_id, tr.full_name, traveler_spend DESC;

-- name: peak_spend_day
SELECT trip_id, expense_date, SUM(amount) AS total
FROM expenses
GROUP BY trip_id, expense_date
ORDER BY total DESC
LIMIT 10;

-- name: expenses_with_segments
SELECT e.expense_id, t.trip_name, e.category, e.amount, e.currency, e.expense_date,
       tr.full_name AS paid_by, i.segment_type, i.title AS segment_title, e.merchant
FROM expenses e
JOIN trips t ON t.trip_id = e.trip_id
JOIN travelers tr ON tr.traveler_id = e.paid_by_id
LEFT JOIN itinerary_segments i ON i.segment_id = e.segment_id
ORDER BY e.expense_date DESC, e.expense_id DESC;