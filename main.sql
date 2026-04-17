-- 1-mashq
WITH grouped AS (
    SELECT 
        user_id,
        visit_date,
        visit_date - INTERVAL (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY visit_date) - 1) DAY AS grp
    FROM user_visits
)
SELECT 
    user_id,
    MIN(visit_date) AS start_date,
    MAX(visit_date) AS end_date,
    COUNT(*) AS consecutive_days
FROM grouped
GROUP BY user_id, grp
HAVING COUNT(*) >= 3
ORDER BY user_id, start_date;
-- 2-mashq
WITH cte AS (
    SELECT 
        id,
        transaction_date,
        amount,
        SUM(amount) OVER (ORDER BY transaction_date) AS running,
        SUM(CASE WHEN amount < 0 THEN 1 ELSE 0 END) OVER (ORDER BY transaction_date) AS reset_group
    FROM transactions
)
SELECT 
    id,
    transaction_date,
    amount,
    running - MIN(running) OVER (PARTITION BY reset_group) AS group_running_total
FROM cte
ORDER BY transaction_date;
