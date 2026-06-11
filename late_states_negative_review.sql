WITH base AS (
  SELECT
    c.customer_state AS state_code,
    r.review_score,
    CASE WHEN julianday(o.order_delivered_customer_date) > julianday(o.order_estimated_delivery_date)
         THEN 1 ELSE 0 END AS is_late
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  JOIN order_reviews r ON o.order_id = r.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
),
names(state_code, state_name) AS (
  VALUES
   ('AC','Acre'),('AL','Alagoas'),('AP','Amapá'),('AM','Amazonas'),
   ('BA','Bahia'),('CE','Ceará'),('DF','Distrito Federal'),('ES','Espírito Santo'),
   ('GO','Goiás'),('MA','Maranhão'),('MT','Mato Grosso'),('MS','Mato Grosso do Sul'),
   ('MG','Minas Gerais'),('PA','Pará'),('PB','Paraíba'),('PR','Paraná'),
   ('PE','Pernambuco'),('PI','Piauí'),('RJ','Rio de Janeiro'),('RN','Rio Grande do Norte'),
   ('RS','Rio Grande do Sul'),('RO','Rondônia'),('RR','Roraima'),('SC','Santa Catarina'),
   ('SP','São Paulo'),('SE','Sergipe'),('TO','Tocantins')
)
SELECT
  b.state_code,
  n.state_name,
  SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) AS bad_reviews,
  SUM(CASE WHEN review_score <= 2 AND is_late = 1 THEN 1 ELSE 0 END) AS late_driven_bad_reviews,
  ROUND(100.0 * SUM(CASE WHEN review_score <= 2 AND is_late = 1 THEN 1 ELSE 0 END)
              / NULLIF(SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END), 0), 1) AS pct_bad_reviews_late
FROM base b
LEFT JOIN names n ON b.state_code = n.state_code
GROUP BY b.state_code, n.state_name
HAVING bad_reviews >= 50
ORDER BY late_driven_bad_reviews DESC;