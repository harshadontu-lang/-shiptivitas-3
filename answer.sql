-- Shiptivity analytics (SQLite). Kanban Board released 2018-06-02. Dates are UTC.

-- PART 1a: daily active users, including days with no logins
WITH RECURSIVE days(day) AS (
  SELECT MIN(date(login_timestamp,'unixepoch')) FROM login_history
  UNION ALL
  SELECT date(day,'+1 day') FROM days
  WHERE day < (SELECT MAX(date(login_timestamp,'unixepoch')) FROM login_history)
)
SELECT d.day,
       CASE WHEN d.day < '2018-06-02' THEN 'before' ELSE 'after' END AS period,
       COUNT(DISTINCT l.user_id) AS daily_active_users
FROM days d
LEFT JOIN login_history l ON date(l.login_timestamp,'unixepoch') = d.day
GROUP BY d.day
ORDER BY d.day;

-- PART 1b: average daily active users before and after
WITH RECURSIVE days(day) AS (
  SELECT MIN(date(login_timestamp,'unixepoch')) FROM login_history
  UNION ALL
  SELECT date(day,'+1 day') FROM days
  WHERE day < (SELECT MAX(date(login_timestamp,'unixepoch')) FROM login_history)
),
dau AS (
  SELECT d.day, COUNT(DISTINCT l.user_id) AS users
  FROM days d
  LEFT JOIN login_history l ON date(l.login_timestamp,'unixepoch') = d.day
  GROUP BY d.day
)
SELECT CASE WHEN day < '2018-06-02' THEN 'before' ELSE 'after' END AS period,
       COUNT(*) AS days, ROUND(AVG(users),2) AS avg_dau
FROM dau GROUP BY period ORDER BY period DESC;

-- PART 2a: status changes by card, by day
-- (rows with a NULL oldStatus are card creation, not a status change)
SELECT date(h.timestamp,'unixepoch') AS day, c.id AS card_id, c.name AS card_name,
       COUNT(*) AS status_changes
FROM card_change_history h
JOIN card c ON c.id = h.cardID
WHERE h.oldStatus IS NOT NULL AND h.oldStatus <> h.newStatus
GROUP BY day, c.id
ORDER BY day, c.id;

-- PART 2b: total status changes per card, including cards never moved
SELECT c.id AS card_id, c.name AS card_name, COUNT(h.id) AS status_changes
FROM card c
LEFT JOIN card_change_history h
  ON h.cardID = c.id AND h.oldStatus IS NOT NULL AND h.oldStatus <> h.newStatus
GROUP BY c.id
ORDER BY status_changes DESC, c.id;
