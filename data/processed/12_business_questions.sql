/* ============================================
   ZIPPTO NIGHT OWL
   12 BUSINESS QUESTIONS
   SQL ANALYSIS
   ============================================ */

USE zippto_night_owl;


/* =====================================================
   ZIPPTO NIGHT OWL
   QUESTION 1: TOTAL DELIVERED ORDERS

   Business Goal:
   Find the total number of successfully delivered orders.

   Business Logic:
   Count only records where order status is DELIVERED.
   ===================================================== */

USE zippto_night_owl;

/* Count all delivered orders */

SELECT
    COUNT(*) AS total_delivered_orders
FROM orders
WHERE status = 'DELIVERED'; 


/* =====================================================
   QUESTION 2: NET GMV BY CITY SINCE LAUNCH

   Business Goal:
   Find which city generates the highest net GMV.

   Business Logic:
   1. Consider orders from launch date onwards.
   2. Calculate net GMV for each city.
   3. Rank cities from highest to lowest.

   Note:
   Refunds are already stored as negative GMV.
   ===================================================== */

SELECT
    city,

    /* Add GMV, including negative refund amounts */
    ROUND(SUM(gmv), 2) AS net_gmv

FROM orders

/* Include orders from 28 September 2026 onwards */
WHERE created_at_ist >= '2026-09-28 00:00:00'

/* Calculate GMV separately for each city */
GROUP BY city

/* Highest GMV city comes first */
ORDER BY net_gmv DESC;



USE zippto_night_owl;

/* =========================================================
   QUESTION 3: NIGHT ORDER SHARE

   Business Goal:
   Calculate what percentage of delivered orders are night
   orders since launch.

   Logic:
   Night = 00:00 to before 04:00 IST.
   Percentage = Night orders / Total orders * 100.
   ========================================================= */

SELECT
    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN HOUR(created_at_ist) < 4 THEN 1
            ELSE 0
        END
    ) AS total_night_orders,

    ROUND(
        SUM(
            CASE
                WHEN HOUR(created_at_ist) < 4 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS night_order_percentage

FROM orders

WHERE status = 'DELIVERED'
  AND created_at_ist >= '2026-09-28 00:00:00';


/* =========================================================
   QUESTION 4: AVERAGE ORDER VALUE - NIGHT VS DAY

   Business Goal:
   Compare the average GMV of night and day orders.

   Logic:
   1. Classify orders into Night and Day.
   2. Calculate average GMV for each group.
   ========================================================= */

SELECT
    CASE
        WHEN HOUR(created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    COUNT(*) AS total_orders,

    ROUND(SUM(gmv), 2) AS total_gmv,

    ROUND(AVG(gmv), 2) AS average_order_value

FROM orders

WHERE status = 'DELIVERED'
  AND created_at_ist >= '2026-09-28 00:00:00'

GROUP BY
    CASE
        WHEN HOUR(created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END

ORDER BY average_order_value DESC;


/* =========================================================
   QUESTION 5: ON-TIME DELIVERY PERCENTAGE

   Business Goal:
   Compare delivery performance between night and day.

   Logic:
   On-time = Actual delivery minutes <= Promised minutes.
   Percentage = On-time orders / Total orders * 100.
   ========================================================= */

SELECT
    CASE
        WHEN HOUR(created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN delivered_minutes <= promised_delivery_minutes
            THEN 1
            ELSE 0
        END
    ) AS on_time_orders,

    ROUND(
        SUM(
            CASE
                WHEN delivered_minutes <= promised_delivery_minutes
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_percentage

FROM orders

WHERE status = 'DELIVERED'
  AND created_at_ist >= '2026-09-28 00:00:00'

GROUP BY
    CASE
        WHEN HOUR(created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END;


/* =========================================================
   QUESTION 6: CONTRIBUTION MARGIN PER ORDER

   Business Goal:
   Calculate how much money Zippto earns or loses per order.

   Cost Sheet:
   Gross margin on goods = 22%
   Packaging cost = Rs. 7 per order
   Night store cost = Rs. 2,300 per enabled store per night.

   Net revenue =
   22% * (GMV - Discount) + Delivery Fee

   Contribution =
   Net Revenue - Rider Cost - Packaging Cost
   - Night Store Cost.

   Important:
   Generate every calendar night and every night-enabled
   store. This includes store-nights with zero orders.
   ========================================================= */

WITH RECURSIVE

/* Step 1: Select delivered orders since launch */
delivered_orders AS (
    SELECT *
    FROM orders
    WHERE status = 'DELIVERED'
      AND created_at_ist >= '2026-09-28 00:00:00'
),

/* Step 2: Generate every calendar date since launch */
calendar_dates AS (
    SELECT DATE('2026-09-28') AS service_date

    UNION ALL

    SELECT DATE_ADD(service_date, INTERVAL 1 DAY)
    FROM calendar_dates
    WHERE service_date < (
        SELECT MAX(DATE(created_at_ist))
        FROM delivered_orders
    )
),

/* Step 3: Calculate fixed cost for all enabled store-nights */
night_store_cost AS (
    SELECT
        COUNT(*) * 2300.00 AS total_night_store_cost

    FROM stores

    CROSS JOIN calendar_dates

    WHERE night_enabled = 1
),

/* Step 4: Calculate revenue and variable costs per period */
order_economics AS (
    SELECT
        CASE
            WHEN HOUR(o.created_at_ist) < 4 THEN 'Night'
            ELSE 'Day'
        END AS time_period,

        COUNT(*) AS total_orders,

        SUM(
            0.22 * (o.gmv - o.discount) + o.delivery_fee
        ) AS total_net_revenue,

        SUM(rc.rider_cost_per_order) AS total_rider_cost,

        COUNT(*) * 7.00 AS total_packaging_cost

    FROM delivered_orders o

    LEFT JOIN rider_cost rc
        ON HOUR(o.created_at_ist) = rc.hour

    GROUP BY
        CASE
            WHEN HOUR(o.created_at_ist) < 4 THEN 'Night'
            ELSE 'Day'
        END
)

/* Step 5: Calculate final contribution margin */
SELECT
    e.time_period,

    e.total_orders,

    ROUND(e.total_net_revenue, 2) AS total_net_revenue,

    ROUND(e.total_rider_cost, 2) AS total_rider_cost,

    ROUND(e.total_packaging_cost, 2) AS total_packaging_cost,

    ROUND(
        CASE
            WHEN e.time_period = 'Night'
            THEN n.total_night_store_cost
            ELSE 0
        END,
        2
    ) AS fixed_night_store_cost,

    ROUND(
        e.total_net_revenue
        - e.total_rider_cost
        - e.total_packaging_cost
        - CASE
            WHEN e.time_period = 'Night'
            THEN n.total_night_store_cost
            ELSE 0
          END,
        2
    ) AS total_contribution_margin,

    ROUND(
        (
            e.total_net_revenue
            - e.total_rider_cost
            - e.total_packaging_cost
            - CASE
                WHEN e.time_period = 'Night'
                THEN n.total_night_store_cost
                ELSE 0
              END
        ) / e.total_orders,
        2
    ) AS contribution_margin_per_order

FROM order_economics e

CROSS JOIN night_store_cost n

ORDER BY e.time_period;


/* =========================================================
   QUESTION 7: CITY WITH MOST NEGATIVE NIGHT MARGIN

   Business Goal:
   Identify which city loses the most money per night order.

   Logic:
   1. Calculate night revenue and variable costs by city.
   2. Calculate fixed cost for every enabled store-night
      in each city, including zero-order nights.
   3. Calculate contribution margin per night order.
   4. Sort from lowest margin to highest.
   ========================================================= */

WITH RECURSIVE

/* Step 1: Generate calendar dates */
calendar_dates AS (
    SELECT DATE('2026-09-28') AS service_date

    UNION ALL

    SELECT DATE_ADD(service_date, INTERVAL 1 DAY)
    FROM calendar_dates
    WHERE service_date < (
        SELECT MAX(DATE(created_at_ist))
        FROM orders
        WHERE status = 'DELIVERED'
          AND created_at_ist >= '2026-09-28 00:00:00'
    )
),

/* Step 2: Calculate fixed store cost by city */
city_store_cost AS (
    SELECT
        s.city,

        COUNT(*) AS total_store_nights,

        COUNT(*) * 2300.00 AS fixed_night_store_cost

    FROM stores s

    CROSS JOIN calendar_dates d

    WHERE s.night_enabled = 1

    GROUP BY s.city
),

/* Step 3: Calculate night order economics by city */
city_night_economics AS (
    SELECT
        o.city,

        COUNT(*) AS total_night_orders,

        SUM(
            0.22 * (o.gmv - o.discount) + o.delivery_fee
        ) AS total_net_revenue,

        SUM(rc.rider_cost_per_order) AS total_rider_cost,

        COUNT(*) * 7.00 AS total_packaging_cost

    FROM orders o

    LEFT JOIN rider_cost rc
        ON HOUR(o.created_at_ist) = rc.hour

    WHERE o.status = 'DELIVERED'
      AND o.created_at_ist >= '2026-09-28 00:00:00'
      AND HOUR(o.created_at_ist) < 4

    GROUP BY o.city
)

/* Step 4: Rank cities by contribution margin per order */
SELECT
    e.city,

    e.total_night_orders,

    ROUND(e.total_net_revenue, 2) AS total_net_revenue,

    ROUND(e.total_rider_cost, 2) AS total_rider_cost,

    ROUND(e.total_packaging_cost, 2) AS total_packaging_cost,

    ROUND(c.fixed_night_store_cost, 2) AS fixed_night_store_cost,

    ROUND(
        e.total_net_revenue
        - e.total_rider_cost
        - e.total_packaging_cost
        - c.fixed_night_store_cost,
        2
    ) AS total_contribution_margin,

    ROUND(
        (
            e.total_net_revenue
            - e.total_rider_cost
            - e.total_packaging_cost
            - c.fixed_night_store_cost
        ) / e.total_night_orders,
        2
    ) AS contribution_margin_per_night_order

FROM city_night_economics e

LEFT JOIN city_store_cost c
    ON e.city = c.city

ORDER BY contribution_margin_per_night_order ASC;


/* =========================================================
   QUESTION 8: NIGHT REPEAT CUSTOMER RATE

   Business Goal:
   Find what percentage of night customers placed
   two or more night orders.

   Logic:
   1. Count night orders for each customer.
   2. Count customers with at least one night order.
   3. Count customers with two or more night orders.
   4. Calculate repeat rate.
   ========================================================= */

WITH customer_night_orders AS (

    /* Count night orders for each customer */
    SELECT
        customer_id,
        COUNT(*) AS night_order_count

    FROM orders

    WHERE status = 'DELIVERED'
      AND created_at_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_at_ist) < 4

    GROUP BY customer_id
)

/* Calculate customer repeat rate */
SELECT
    COUNT(*) AS total_night_customers,

    SUM(
        CASE
            WHEN night_order_count >= 2 THEN 1
            ELSE 0
        END
    ) AS repeat_night_customers,

    ROUND(
        SUM(
            CASE
                WHEN night_order_count >= 2 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS night_repeat_rate_percentage

FROM customer_night_orders;


/* =========================================================
   QUESTION 9: REFUND RATE - NIGHT VS DAY

   Business Goal:
   Compare the refunded GMV percentage for night and day.

   Logic:
   1. Find each refund's original delivered order.
   2. Use the original order time to classify Night or Day.
   3. Calculate refunded GMV as a positive amount.
   4. Divide refunded GMV by delivered GMV.

   Note:
   Refund order IDs end with -R.
   Refunds are separate negative GMV rows.
   ========================================================= */

WITH refund_by_original_order AS (

    /* Link refund rows to their original order IDs */
    SELECT
        SUBSTRING(
            order_id,
            1,
            CHAR_LENGTH(order_id) - 2
        ) AS original_order_id,

        SUM(ABS(gmv)) AS refunded_gmv

    FROM orders

    WHERE status = 'REFUNDED'

    GROUP BY
        SUBSTRING(
            order_id,
            1,
            CHAR_LENGTH(order_id) - 2
        )
)

/* Calculate refund rate using original order period */
SELECT
    CASE
        WHEN HOUR(o.created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    COUNT(*) AS total_delivered_orders,

    ROUND(SUM(o.gmv), 2) AS total_delivered_gmv,

    ROUND(
        SUM(COALESCE(r.refunded_gmv, 0)),
        2
    ) AS total_refunded_gmv,

    ROUND(
        SUM(COALESCE(r.refunded_gmv, 0)) * 100.0
        / NULLIF(SUM(o.gmv), 0),
        2
    ) AS refund_rate_percentage

FROM orders o

LEFT JOIN refund_by_original_order r
    ON o.order_id = r.original_order_id

WHERE o.status = 'DELIVERED'
  AND o.created_at_ist >= '2026-09-28 00:00:00'

GROUP BY
    CASE
        WHEN HOUR(o.created_at_ist) < 4 THEN 'Night'
        ELSE 'Day'
    END;


/* =========================================================
   QUESTION 10: DUPLICATE ORDER ROW AUDIT

   Business Goal:
   Find duplicate order IDs remaining in the cleaned table.

   Important:
   This does NOT calculate how many duplicates were
   removed from the original raw CSV.
   The raw orders table is not currently imported.
   ========================================================= */

SELECT
    COUNT(*) AS cleaned_order_rows,

    COUNT(DISTINCT order_id) AS unique_order_ids,

    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_order_ids_remaining

FROM orders;


/* =========================================================
   QUESTION 11: UTC TIMESTAMP AUDIT

   Business Goal:
   Count rows containing valid UTC timestamps.

   Important:
   This query checks the cleaned table only.
   The official question asks for raw CSV rows.
   ========================================================= */

SELECT
    source_system,

    COUNT(*) AS cleaned_rows_with_valid_utc_timestamp

FROM orders

WHERE CAST(created_at_utc AS CHAR) NOT LIKE '0000-%'

GROUP BY source_system

ORDER BY cleaned_rows_with_valid_utc_timestamp DESC;


/* =========================================================
   QUESTION 12: FREE DELIVERY EXPERIMENT

   Business Goal:
   Compare night orders per assigned user between:
   1. Free delivery group
   2. Control group

   Logic:
   1. Count all assigned customers in each group.
   2. Count delivered night orders for each group.
   3. Divide night orders by assigned users.
   4. Calculate percentage lift.

   Lift =
   (Free Delivery Rate - Control Rate)
   / Control Rate * 100
   ========================================================= */

WITH assigned_users AS (

    /* Count assigned customers in each experiment group */
    SELECT
        experiment_group,

        COUNT(DISTINCT customer_id) AS assigned_users

    FROM experiment_assignment

    WHERE assigned_at >= '2026-09-28'

    GROUP BY experiment_group
),

night_orders_by_group AS (

    /* Count delivered night orders for each group */
    SELECT
        ea.experiment_group,

        COUNT(o.order_id) AS total_night_orders

    FROM experiment_assignment ea

    LEFT JOIN orders o
        ON ea.customer_id = o.customer_id
        AND o.status = 'DELIVERED'
        AND o.created_at_ist >= '2026-09-28 00:00:00'
        AND HOUR(o.created_at_ist) < 4

    WHERE ea.assigned_at >= '2026-09-28'

    GROUP BY ea.experiment_group
),

group_results AS (

    /* Calculate night orders per assigned user */
    SELECT
        a.experiment_group,

        a.assigned_users,

        COALESCE(n.total_night_orders, 0) AS total_night_orders,

        ROUND(
            COALESCE(n.total_night_orders, 0) * 1.0
            / NULLIF(a.assigned_users, 0),
            4
        ) AS night_orders_per_assigned_user

    FROM assigned_users a

    LEFT JOIN night_orders_by_group n
        ON a.experiment_group = n.experiment_group
)

/* Compare both groups and calculate percentage lift */
SELECT
    MAX(
        CASE
            WHEN experiment_group = 'free_delivery'
            THEN assigned_users
        END
    ) AS free_delivery_assigned_users,

    MAX(
        CASE
            WHEN experiment_group = 'free_delivery'
            THEN total_night_orders
        END
    ) AS free_delivery_night_orders,

    MAX(
        CASE
            WHEN experiment_group = 'free_delivery'
            THEN night_orders_per_assigned_user
        END
    ) AS free_delivery_orders_per_user,

    MAX(
        CASE
            WHEN experiment_group = 'control'
            THEN assigned_users
        END
    ) AS control_assigned_users,

    MAX(
        CASE
            WHEN experiment_group = 'control'
            THEN total_night_orders
        END
    ) AS control_night_orders,

    MAX(
        CASE
            WHEN experiment_group = 'control'
            THEN night_orders_per_assigned_user
        END
    ) AS control_orders_per_user,

    ROUND(
        (
            MAX(
                CASE
                    WHEN experiment_group = 'free_delivery'
                    THEN night_orders_per_assigned_user
                END
            )
            -
            MAX(
                CASE
                    WHEN experiment_group = 'control'
                    THEN night_orders_per_assigned_user
                END
            )
        ) * 100.0
        /
        NULLIF(
            MAX(
                CASE
                    WHEN experiment_group = 'control'
                    THEN night_orders_per_assigned_user
                END
            ),
            0
        ),
        2
    ) AS percentage_lift

FROM group_results;
