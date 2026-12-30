USE feedback;

-- ============================================================
-- 0. COMBINED VIEWS (used by SQL below and Power BI later)
-- ============================================================
CREATE OR REPLACE VIEW v_all_reviews AS
SELECT
    'Blinkit' AS company,
    id, date, DATE(week) AS week_date, rating, review, category, sentiment,
    CASE WHEN DATE(week) BETWEEN '2026-10-05' AND '2026-12-21' THEN 1 ELSE 0 END AS is_full_week
FROM blinkit_reviews
UNION ALL
SELECT
    'Zepto' AS company,
    id, date, DATE(week) AS week_date, rating, review, category, sentiment,
    CASE WHEN DATE(week) BETWEEN '2026-10-05' AND '2026-12-21' THEN 1 ELSE 0 END AS is_full_week
FROM zepto_reviews;

CREATE OR REPLACE VIEW v_all_weekly_volume AS
SELECT
    'Blinkit' AS company,
    DATE(week) AS week_date, total_reviews, one_star_reviews, negative_reviews, avg_rating,
    CASE WHEN DATE(week) BETWEEN '2026-10-05' AND '2026-12-21' THEN 1 ELSE 0 END AS is_full_week
FROM blinkit_weekly_volume
UNION ALL
SELECT
    'Zepto' AS company,
    DATE(week) AS week_date, total_reviews, one_star_reviews, negative_reviews, avg_rating,
    CASE WHEN DATE(week) BETWEEN '2026-10-05' AND '2026-12-21' THEN 1 ELSE 0 END AS is_full_week
FROM zepto_weekly_volume;


-- ============================================================
-- Q1. Which issues are most common and most damaging?
-- ============================================================
SELECT
    company,
    category,
    COUNT(*) AS reviews,
    ROUND(AVG(rating), 2) AS avg_rating,
    SUM(rating = 1) AS one_star,
    SUM(5 - rating) AS priority_score
FROM v_all_reviews
WHERE category <> 'none'
GROUP BY company, category
ORDER BY company, priority_score DESC;


-- ============================================================
-- Q2. What share of 1-star reviews does each issue make up?
-- ============================================================
SELECT
    company,
    category,
    COUNT(*) AS one_star_reviews,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY company), 1) AS pct_of_one_star
FROM v_all_reviews
WHERE rating = 1
GROUP BY company, category
ORDER BY company, pct_of_one_star DESC;


-- ============================================================
-- Q3A. Weekly share of each issue (full weeks only, for trends)
-- ============================================================
WITH weekly AS (
    SELECT company, week_date, category, COUNT(*) AS n
    FROM v_all_reviews
    WHERE is_full_week = 1
    GROUP BY company, week_date, category
)
SELECT
    company,
    week_date,
    category,
    n,
    ROUND(100.0 * n / SUM(n) OVER (PARTITION BY company, week_date), 1) AS share_pct
FROM weekly
WHERE category <> 'none'
ORDER BY company, category, week_date;


-- ============================================================
-- Q3B. Trend Summary: Early 6 Weeks vs Recent 6 Weeks (Is it growing?)
-- ============================================================
WITH periods AS (
    SELECT
        company,
        category,
        CASE WHEN week_date < '2026-11-16' THEN 'Early_6W' ELSE 'Recent_6W' END AS period
    FROM v_all_reviews
    WHERE is_full_week = 1
),
counts AS (
    SELECT
        company,
        period,
        category,
        COUNT(*) AS n,
        SUM(COUNT(*)) OVER (PARTITION BY company, period) AS total_n
    FROM periods
    GROUP BY company, period, category
)
SELECT
    company,
    category,
    ROUND(MAX(CASE WHEN period = 'Early_6W'  THEN 100.0 * n / total_n END), 1) AS early_6w_pct,
    ROUND(MAX(CASE WHEN period = 'Recent_6W' THEN 100.0 * n / total_n END), 1) AS recent_6w_pct,
    ROUND(
        MAX(CASE WHEN period = 'Recent_6W' THEN 100.0 * n / total_n END)
      - MAX(CASE WHEN period = 'Early_6W'  THEN 100.0 * n / total_n END), 1
    ) AS change_pp
FROM counts
WHERE category <> 'none'
GROUP BY company, category
ORDER BY company, change_pp DESC;


-- ============================================================
-- Q4. Raw Weekly Volume Check (Did any outage/spike happen?)
-- ============================================================
SELECT
    company,
    week_date,
    total_reviews,
    one_star_reviews,
    ROUND(100.0 * one_star_reviews / total_reviews, 1) AS one_star_pct,
    avg_rating
FROM v_all_weekly_volume
WHERE is_full_week = 1
ORDER BY company, week_date;


-- ============================================================
-- Q5. Head-to-Head Benchmark: Blinkit vs Zepto (Complaint Share %)
-- ============================================================
WITH cat_share AS (
    SELECT
        company,
        category,
        COUNT(*) AS n,
        ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY company), 1) AS share_pct,
        ROUND(AVG(rating), 2) AS avg_rating
    FROM v_all_reviews
    GROUP BY company, category
)
SELECT
    category,
    MAX(CASE WHEN company = 'Blinkit' THEN share_pct  END) AS blinkit_pct,
    MAX(CASE WHEN company = 'Zepto'   THEN share_pct  END) AS zepto_pct,
    ROUND(
        MAX(CASE WHEN company = 'Blinkit' THEN share_pct END)
      - MAX(CASE WHEN company = 'Zepto'   THEN share_pct END), 1
    ) AS diff_pp,
    MAX(CASE WHEN company = 'Blinkit' THEN avg_rating END) AS blinkit_rating,
    MAX(CASE WHEN company = 'Zepto'   THEN avg_rating END) AS zepto_rating
FROM cat_share
GROUP BY category
ORDER BY blinkit_pct DESC;
