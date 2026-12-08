-- 3580. Find Consistently Improving Employees
-- CTE + ROW_NUMBER + MULTIPLE JOINS  

WITH cte AS
(
    SELECT
        employee_id,
        ROW_NUMBER() OVER(PARTITION BY employee_id ORDER BY review_date DESC) rno,
        review_date,
        rating
    FROM
        performance_reviews 
)

SELECT
    c1.employee_id,
    e.name,
    (c1.rating-c3.rating) improvement_score 
FROM
    cte c1
LEFT JOIN
    cte c2
ON 
    c1.employee_id = c2.employee_id AND  
    c2.rno = 2 AND 
    c2.review_date<c1.review_date
LEFT JOIN
    cte c3
ON 
    c1.employee_id = c3.employee_id AND 
    c3.rno = 3 AND 
    c3.review_date<c2.review_date
LEFT JOIN
    employees e
ON 
    c1.employee_id = e.employee_id
WHERE 
    c1.rating > c2.rating AND 
    c2.rating > c3.rating 
ORDER BY
    improvement_score DESC,
    name
  
-------------------------------------------------------------------
-------------------------------------------------------------------
  
-- 3580. Find Consistently Improving Employees
-- WINDOW + LEAD + LAG + ROW_NUMBER + JOIN + CTE
WITH cte AS
(
    SELECT
        employee_id,
        ROW_NUMBER() OVER(PARTITION BY employee_id ORDER BY review_date DESC) rno,
        rating
    FROM
        performance_reviews
)

,cte1 as
(
    SELECT
        e.employee_id,
        e.name, 
        LAG(rating) OVER w lags,
        rating,
        LEAD(rating) OVER w leads,
        rno
    FROM
        cte c
    LEFT JOIN
        employees e
    ON
        e.employee_id = c.employee_id
    WHERE
        rno<=3
    WINDOW w AS(
        PARTITION BY
            employee_id
        ORDER BY
            rno
    )
)

SELECT
    employee_id,
    name,
    (lags - leads) improvement_score
FROM
    cte1
WHERE
    rno =2 AND 
    lags>rating AND 
    rating > leads
ORDER BY
    improvement_score DESC,
    name
