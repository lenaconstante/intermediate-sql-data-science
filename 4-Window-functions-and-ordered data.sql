/*
This data comes from a LinkedIn Learning training called Intermediate SQL for Data Scientists
This script refers to the 'Window functions and ordered data' module
*/

/******************************************************************
--- Window functions and ordered data
*******************************************************************/

-- For each employee, show their details alongside the lowest salary in their department.
-- FIRST_VALUE is a window function — unlike GROUP BY it keeps all individual rows,
-- allowing each employee to be compared against their department group.
-- OVER (...)                   — defines the window (which rows to look at)
-- PARTITION BY department_id   — restart the calculation for each department
-- ORDER BY salary ASC          — sort lowest first so FIRST_VALUE picks the minimum
-- first_sal                    — alias for the resulting column
SELECT
   department_id,
   last_name,
   salary,
   FIRST_VALUE(salary) OVER (
      PARTITION BY department_id   -- scope the window to each department
      ORDER BY salary ASC          -- lowest salary rises to the top of the window
   ) first_sal                     -- FIRST_VALUE then picks that lowest salary
FROM data_sci.employees;

-- For each employee, show their salary alongside the average salary in their department.
-- No ORDER BY inside the window — AVG looks at all rows in the partition at once,
-- so every employee in the same department sees the same average.
SELECT
   department_id,
   salary,
   AVG(salary) OVER (
      PARTITION BY department_id   -- calculate average separately per department
   )
FROM data_sci.employees;

-- Divide employees within each department into 4 equal salary bands (quartiles).
-- NTILE(4) numbers each row 1-4, where 1 = top earners, 4 = lowest earners.
-- Useful for identifying which salary bracket an employee falls into.
SELECT
   department_id,
   salary,
   NTILE(4) OVER (
      PARTITION BY department_id   -- rank within each department separately
      ORDER BY salary DESC         -- highest salary gets quartile 1
   ) AS quartile
FROM data_sci.employees;

-- For each employee, show the 5th highest salary in their department alongside their own row.
-- NTH_VALUE(salary, 5) looks at the ordered window and returns the value at position 5.
-- If a department has fewer than 5 employees, the result will be NULL.
SELECT
   department_id,
   last_name,
   salary,
   NTH_VALUE(salary, 5) OVER (
      PARTITION BY department_id   -- scope to each department
      ORDER BY salary DESC         -- rank highest salary first, so position 5 = 5th highest
   )
FROM data_sci.employees;

-- Rank ALL employees by salary across the entire company.
-- Gaps appear in ranking when salaries are tied e.g. two employees
-- sharing 1st place means the next rank is 3rd, not 2nd.
SELECT
   last_name,
   salary,
   RANK() OVER (
      ORDER BY salary DESC -- highest salary = rank 1
   )
FROM data_sci.employees;

-- Same as above but ranking resets for each department.
-- Each department has its own #1, #2, #3 etc.
SELECT
   department_id,
   last_name,
   salary,
   RANK() OVER (
      PARTITION BY department_id   -- restart ranking for each department
      ORDER BY salary DESC         -- highest salary = rank 1 within that department
   )
FROM data_sci.employees;

-- For each employee, show the salary of the person ranked just below them
-- in the same department. The last (lowest paid) employee gets NULL
-- as there is nobody below them.
-- LEAD looks forward (down) in the ordered window.
SELECT
   department_id,
   last_name,
   salary,
   LEAD(salary) OVER (
      PARTITION BY department_id   -- scope to each department
      ORDER BY salary DESC         -- next row down = next lower salary
   )
FROM data_sci.employees;

-- Same as LEAD above but skips 3 positions ahead instead of 1.
-- Shows the salary of the employee ranked 3 places below in the same department.
-- Returns NULL if fewer than 3 employees exist below the current row.
SELECT
   department_id,
   last_name,
   salary,
   LEAD(salary, 3) OVER (
      PARTITION BY department_id   -- scope to each department
      ORDER BY salary DESC         -- jump 3 rows down the salary ranking
   )
FROM data_sci.employees;

-- For each employee, show the salary of the person ranked 3 places ABOVE them
-- in the same department. LAG looks backward (up) in the ordered window.
-- The top 3 earners in each department will return NULL.
SELECT
   department_id,
   last_name,
   salary,
   LAG(salary, 3) OVER (
      PARTITION BY department_id   -- scope to each department
      ORDER BY salary DESC         -- jump 3 rows up the salary ranking
   )
FROM data_sci.employees;

-- Same as LAG above but only looks 1 position back.
-- Shows the salary of the person ranked just above in the same department.
-- The top earner in each department gets NULL as nobody is above them.
SELECT
   department_id,
   last_name,
   salary,
   LAG(salary) OVER (
      PARTITION BY department_id   -- scope to each department
      ORDER BY salary DESC         -- previous row up = next higher salary
   )
FROM data_sci.employees;

-- Assign each employee to a salary band (bucket) out of 10 equal bands
-- between £0 and £150,000.
-- WIDTH_BUCKET divides the range into equal sized buckets and returns
-- which bucket (1-10) the employee's salary falls into.
-- WIDTH_BUCKET(salary, 0, 150000, 10) means:
--   salary     — the value to place into a bucket
--   0          — the start of the range
--   150,000    — the end of the range
--   10         — how many equal buckets to create (each bucket = £15,000 wide)
-- e.g:
-- | salary  | bucket |
-- | 14,000  | 1      |  <- falls in £0 - £15,000
-- | 30,000  | 2      |  <- falls in £15,001 - £30,000
-- | 142,000 | 10     |  <- falls in £135,001 - £150,000
-- Note: salaries above £150,000 return bucket 11 (overflow bucket)
SELECT
   department_id,
   last_name,
   salary,
   WIDTH_BUCKET(salary, 0, 150000, 10)  -- which of the 10 salary bands does this employee fall into?
FROM data_sci.employees;

-- For each employee, show what percentage of employees earn the same or less than them.
-- CUME_DIST (cumulative distribution) returns a value between 0 and 1,
-- multiplying by 100 and rounding converts it to a readable percentage.
--
-- The::numeric cast is PostgreSQL syntax to convert the result to a
-- numeric type so ROUND() can be applied to it.
--
-- e.g:
-- | last_name | salary  | cume_dist |
-- | Smith     | 120,000 | 95.00     |  <- earns more than 95% of all employees
-- | Jones     | 45,000  | 40.00     |  <- earns more than 40% of all employees
SELECT
   department_id,
   last_name,
   salary,
   ROUND(
      (CUME_DIST() OVER (
         ORDER BY salary DESC    -- rank from highest to lowest salary
      ) * 100)::numeric,         -- convert to percentage, cast to numeric for ROUND()
   2)                            -- round to 2 decimal places
FROM data_sci.employees
ORDER BY salary DESC; -- display highest earners at the top

-- Use a CTE (Common Table Expression) to find the total and average salary
-- of employees based in eastern regions.
-- A CTE is defined with the WITH keyword and acts like a temporary named
-- result set that can be referenced in the main query below it.
-- It makes the query easier to read and avoids repeating subquery logic.
-- The query is split into two logical steps:
--   Step 1 (CTE)        — identify all eastern region IDs
--   Step 2 (main query) — use those IDs to filter employees and calculate salary stats
WITH east_regions AS (
   -- Step 1: find the IDs of all regions with 'east' in their name
   SELECT id
   FROM data_sci.company_regions cr
   WHERE region_name LIKE '%east%'    -- % wildcard matches anything before or after 'east'
                                      -- e.g. matches 'North East', 'East Midlands', 'South-East'
)
	-- Step 2: sum and average the salaries of employees in those eastern regions
SELECT SUM(salary), -- total salary bill for eastern region employees
   ROUND(AVG(salary), 2) -- average salary rounded to 2 decimal places
FROM data_sci.employees e2
WHERE e2.region_id IN (SELECT id FROM east_regions)  -- only include employees in an eastern region
