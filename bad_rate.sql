WITH base AS (
  SELECT
    r.review_score,
    CASE WHEN julianday(o.order_delivered_customer_date) > julianday(o.order_estimated_delivery_date)
         THEN 1 ELSE 0 END AS is_late
  FROM orders o
  JOIN order_reviews r ON o.order_id = r.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
  -- 負評率：準時的訂單 vs 遲到的訂單
  ROUND(100.0 * SUM(CASE WHEN is_late=0 AND review_score<=2 THEN 1 ELSE 0 END)
              / SUM(CASE WHEN is_late=0 THEN 1 ELSE 0 END), 1) AS bad_rate_ontime,
  ROUND(100.0 * SUM(CASE WHEN is_late=1 AND review_score<=2 THEN 1 ELSE 0 END)
              / SUM(CASE WHEN is_late=1 THEN 1 ELSE 0 END), 1) AS bad_rate_late,
  -- 負評中來自遲到的比例（你要的橋接數字）
  ROUND(100.0 * SUM(CASE WHEN review_score<=2 AND is_late=1 THEN 1 ELSE 0 END)
              / SUM(CASE WHEN review_score<=2 THEN 1 ELSE 0 END), 1) AS pct_bad_reviews_late
FROM base;