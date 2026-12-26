
USE zippto_night_owl;

/*
========================================================
ZIPPTO NIGHT OWL - FINAL BUSINESS RESULTS
Night: 00:00 to 04:00 IST
Launch: 28 September 2026
========================================================
*/


/* Q1: Total cleaned delivered orders - all 16 weeks */

SELECT
    COUNT(*) AS total_delivered_orders
FROM orders
WHERE status = 'DELIVERED';


/* Q2: Net GMV by city since launch
   Net GMV = Delivered GMV - Refund GMV
   Refund rows are linked to their original orders.
*/

WITH delivered AS (
    SELECT
        order_id,
        city,
        created_at_ist,
        gmv
    FROM orders
    WHERE status = 'DELIVERED'
      AND created_at_ist >= '2026-09-28 00:00:00'
),
refunds AS (
    SELECT
        REPLACE(order_id, '-R', '') AS original_order_id,
        SUM(gmv) AS refund_gmv
    FROM orders
    WHERE status = 'REFUNDED'
    GROUP BY REPLACE(order_id, '-R', '')
)
SELECT
    d.city,
    ROUND(SUM(d.gmv) + SUM(COALESCE(r.refund_gmv, 0)), 2)
        AS net_gmv
FROM delivered d
LEFT JOIN refunds r
    ON d.order_id = r.original_order_id
GROUP BY d.city
ORDER BY net_gmv DESC;


/* Q3: Percentage of delivered orders that are night orders */

SELECT
    ROUND(
        SUM(CASE WHEN HOUR(created_at_ist) < 4 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS night_order_share_percentage
FROM orders
WHERE status = 'DELIVERED'
  AND created_at_ist >= '2026-09-28 00:00:00';


/* Q4: Average order value - Night vs Day */

SELECT
    CASE
        WHEN HOUR(created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END AS time_period,
    COUNT(*) AS total_orders,
    ROUND(AVG(gmv), 2) AS average_order_value
FROM orders
WHERE status = 'DELIVERED'
  AND created_at_ist >= '2026-09-28 00:00:00'
GROUP BY time_period
ORDER BY time_period;


/* Q5: On-time delivery percentage - Night vs Day */

SELECT
    CASE
        WHEN HOUR(created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END AS time_period,
    COUNT(*) AS total_orders,
    SUM(
        CASE
            WHEN delivered_minutes <= promised_minutes THEN 1
            ELSE 0
        END
    ) AS on_time_orders,
    ROUND(
        SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_percentage
FROM orders
WHERE status = 'DELIVERED'
  AND created_at_ist >= '2026-09-28 00:00:00'
GROUP BY time_period
ORDER BY time_period;


/* Q6: Contribution margin per order - Night vs Day
   Net revenue = 22% of (GMV - discount) + delivery fee
   Deduct rider cost and packaging cost.
   Deduct all enabled-store night costs, including
   store-nights with zero orders.
*/

WITH order_margin AS (
    SELECT
        CASE
            WHEN HOUR(o.created_at_ist) < 4 THEN 'Night'
            ELSE 'Day'
        END AS time_period,
        o.store_id,
        (
            0.22 * (o.gmv - o.discount)
            + o.delivery_fee
            - rc.rider_cost_per_order
            - 7.00
        ) AS contribution_before_store_cost
    FROM orders o
    JOIN rider_cost rc
        ON HOUR(o.created_at_ist) = rc.hour
    WHERE o.status = 'DELIVERED'
      AND o.created_at_ist >= '2026-09-28 00:00:00'
),
order_totals AS (
    SELECT
        time_period,
        COUNT(*) AS total_orders,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM order_margin
    GROUP BY time_period
),
night_cost AS (
    SELECT
        COUNT(*) * 2300.00
        * (DATEDIFF(
            (SELECT DATE(MAX(created_at_ist))
             FROM orders
             WHERE status = 'DELIVERED'),
            '2026-09-28'
        ) + 1) AS total_night_store_cost
    FROM stores
    WHERE night_enabled = 1
)
SELECT
    ot.time_period,
    ot.total_orders,
    ROUND(ot.contribution_before_store_cost, 2)
        AS contribution_before_store_cost,
    ROUND(
        CASE
            WHEN ot.time_period = 'Night'
            THEN nc.total_night_store_cost
            ELSE 0
        END,
        2
    ) AS night_store_cost,
    ROUND(
        (
            ot.contribution_before_store_cost
            - CASE
                WHEN ot.time_period = 'Night'
                THEN nc.total_night_store_cost
                ELSE 0
              END
        ) / ot.total_orders,
        2
    ) AS contribution_margin_per_order
FROM order_totals ot
CROSS JOIN night_cost nc;


/* Q7: City with the most negative night contribution margin
   Night store cost is allocated to every enabled store-night.
*/

WITH night_orders AS (
    SELECT
        o.city,
        o.store_id,
        (
            0.22 * (o.gmv - o.discount)
            + o.delivery_fee
            - rc.rider_cost_per_order
            - 7.00
        ) AS contribution_before_store_cost
    FROM orders o
    JOIN rider_cost rc
        ON HOUR(o.created_at_ist) = rc.hour
    WHERE o.status = 'DELIVERED'
      AND o.created_at_ist >= '2026-09-28 00:00:00'
      AND HOUR(o.created_at_ist) < 4
),
city_margin AS (
    SELECT
        city,
        COUNT(*) AS total_night_orders,
        SUM(contribution_before_store_cost) AS contribution_before_store_cost
    FROM night_orders
    GROUP BY city
),
city_store_cost AS (
    SELECT
        city,
        COUNT(*) * 2300.00
        * (DATEDIFF(
            (SELECT DATE(MAX(created_at_ist))
             FROM orders
             WHERE status = 'DELIVERED'),
            '2026-09-28'
        ) + 1) AS fixed_night_store_cost
    FROM stores
    WHERE night_enabled = 1
    GROUP BY city
)
SELECT
    cm.city,
    cm.total_night_orders,
    ROUND(cs.fixed_night_store_cost, 2) AS fixed_night_store_cost,
    ROUND(
        (
            cm.contribution_before_store_cost
            - cs.fixed_night_store_cost
        ),
        2
    ) AS total_contribution_margin,
    ROUND(
        (
            cm.contribution_before_store_cost
            - cs.fixed_night_store_cost
        ) / cm.total_night_orders,
        2
    ) AS contribution_margin_per_night_order
FROM city_margin cm
JOIN city_store_cost cs
    ON cm.city = cs.city
ORDER BY contribution_margin_per_night_order ASC;


/* Q8: Night repeat customer rate */

WITH customer_night_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS night_order_count
    FROM orders
    WHERE status = 'DELIVERED'
      AND created_at_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_at_ist) < 4
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS total_night_customers,
    SUM(
        CASE WHEN night_order_count >= 2 THEN 1 ELSE 0 END
    ) AS repeat_night_customers,
    ROUND(
        SUM(
            CASE WHEN night_order_count >= 2 THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*),
        2
    ) AS night_repeat_rate_percentage
FROM customer_night_orders;


/* Q9: Refund rate - Night vs Day
   Refunds are linked to original delivered orders.
*/

WITH delivered AS (
    SELECT
        order_id,
        gmv,
        CASE
            WHEN HOUR(created_at_ist) < 4 THEN 'Night'
            ELSE 'Day'
        END AS time_period
    FROM orders
    WHERE status = 'DELIVERED'
      AND created_at_ist >= '2026-09-28 00:00:00'
),
refunds AS (
    SELECT
        REPLACE(order_id, '-R', '') AS original_order_id,
        SUM(gmv) AS refund_gmv
    FROM orders
    WHERE status = 'REFUNDED'
    GROUP BY REPLACE(order_id, '-R', '')
)
SELECT
    d.time_period,
    ROUND(SUM(ABS(COALESCE(r.refund_gmv, 0))), 2)
        AS refunded_gmv,
    ROUND(SUM(d.gmv), 2) AS delivered_gmv,
    ROUND(
        SUM(ABS(COALESCE(r.refund_gmv, 0))) * 100.0
        / SUM(d.gmv),
        2
    ) AS refund_rate_percentage
FROM delivered d
LEFT JOIN refunds r
    ON d.order_id = r.original_order_id
GROUP BY d.time_period
ORDER BY d.time_period;


/* Q10: Duplicate order rows removed during cleaning
   Requires the original raw table: orders_raw.
*/

SELECT
    COUNT(*) AS raw_order_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_order_rows
FROM orders_raw;


/* Q11: Raw rows with timestamps stamped in UTC
   Requires the original raw table: orders_raw.
   Check source_system values if your dataset uses
   a different UTC label.
*/

SELECT
    COUNT(*) AS raw_utc_timestamp_rows
FROM orders_raw
WHERE UPPER(source_system) LIKE '%UTC%';


/* Q12: Night orders per assigned user - Experiment
   Compare free_delivery with control.
*/

WITH night_orders_per_customer AS (
    SELECT
        customer_id,
        COUNT(*) AS night_order_count
    FROM orders
    WHERE status = 'DELIVERED'
      AND created_at_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_at_ist) < 4
    GROUP BY customer_id
),
group_results AS (
    SELECT
        ea.experiment_group,
        COUNT(DISTINCT ea.customer_id) AS assigned_users,
        SUM(COALESCE(n.night_order_count, 0)) AS total_night_orders
    FROM experiment_assignment ea
    LEFT JOIN night_orders_per_customer n
        ON ea.customer_id = n.customer_id
    GROUP BY ea.experiment_group
),
rates AS (
    SELECT
        experiment_group,
        assigned_users,
        total_night_orders,
        total_night_orders * 1.0 / assigned_users
            AS night_orders_per_assigned_user
    FROM group_results
)
SELECT
    experiment_group,
    assigned_users,
    total_night_orders,
    ROUND(night_orders_per_assigned_user, 4)
        AS night_orders_per_assigned_user,
    ROUND(
        (
            MAX(CASE
                WHEN experiment_group = 'free_delivery'
                THEN night_orders_per_assigned_user
            END) OVER ()
            -
            MAX(CASE
                WHEN experiment_group = 'control'
                THEN night_orders_per_assigned_user
            END) OVER ()
        )
        * 100.0
        /
        NULLIF(
            MAX(CASE
                WHEN experiment_group = 'control'
                THEN night_orders_per_assigned_user
            END) OVER (),
            0
        ),
        2
    ) AS experiment_lift_percentage
FROM rates;
