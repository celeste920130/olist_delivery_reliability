WITH base AS (
  SELECT
    c.customer_state AS state_code,
    r.review_score,
    julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date) AS delay_days
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  JOIN order_reviews r ON o.order_id = r.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
  state_code,
  CASE
    WHEN delay_days <= 0 THEN '0 on-time/early '
    WHEN delay_days <= 3 THEN '1-3 days'
    WHEN delay_days <= 7 THEN '4-7 days'
    ELSE 'more than 8 days'
  END AS delay_bucket,
  COUNT(*) AS orders_cnt,
  ROUND(AVG(review_score), 2) AS avg_review
FROM base
GROUP BY state_code, delay_bucket
ORDER BY state_code, MIN(delay_days);

