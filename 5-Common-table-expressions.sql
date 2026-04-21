/*
This data comes from a LinkedIn Learning training called Intermediate SQL for Data Scientists
This script refers to the 'Common Table Expressions' module
*/

/******************************************************************
--- Common Table Expressions
*******************************************************************/

-- Find all regions whose total salary bill is above the average regional salary spend.
-- Average is calculated as total salary across all regions divided by 7 (number of regions).
-- This uses TWO CTEs chained together, each building on the previous:
--   CTE 1 (region_salaries)      — calculate total salary per region
--   CTE 2 (top_region_salaries)  — filter to only regions above the average spend
--   Main query                   — return the full details of those top regions
WITH region_salaries AS (
   -- Step 1: total up the salary bill for each region
   SELECT
      e.region_id,
      SUM(e.salary) region_salary       -- total salary spend per region
   FROM data_sci.employees e
   GROUP BY region_id
),
top_region_salaries AS (
   -- Step 2: keep only regions that spend above the average (total / 7)
   -- Note: hardcoding 7 assumes there are always 7 regions — if that changes
   -- this query will silently return wrong results. AVG() would be safer here.
   SELECT region_id
   FROM region_salaries                   -- reference the first CTE directly
   WHERE
      region_salary > (
         SELECT SUM(region_salary) / 7  -- average regional salary spend
         FROM region_salaries
      )
)
	-- Step 3: return full salary details for the top spending regions only
	SELECT *
	FROM region_salaries
	WHERE region_id IN (SELECT region_id FROM top_region_salaries)

-- Build a table representing a company org structure as a hierarchy.
-- Each department has an ID, a name, and a reference back to its
-- parent department — this is called a SELF-REFERENCING table, because
-- the parent_department_id column points back to the id column
-- in the same table.

-- Step 1: drop the table if it already exists to avoid errors on re-run
DROP TABLE IF EXISTS data_sci.org_structure;

-- Step 2: create the table with three columns:
--   id                   — unique identifier for each department
--   department_name      — human readable name
--   parent_department_id — points to the id of the parent department
--                          NULL means this is the top of the hierarchy (CEO Office)
CREATE TABLE data_sci.org_structure (
    id INTEGER,
    department_name TEXT,
    parent_department_id INTEGER
);

-- Step 3: populate the table with the org hierarchy.
-- The structure looks like this:
--
--           CEO Office (1)
--          /              \
--    VP Sales (2)    VP Operations (3)
--    /       \            /         \
-- Northeast  Northwest  Infrastructure  Management
-- Sales (4)  Sales (5)  Operations (6)  Operations (7)
--
-- parent_department_id = NULL means no parent (root of the tree)
-- parent_department_id = 1    means reports directly to CEO Office
-- parent_department_id = 2    means reports to VP Sales
-- parent_department_id = 3    means reports to VP Operations

INSERT INTO data_sci.org_structure VALUES
   (1, 'CEO Office',                  NULL),  -- top of the hierarchy, no parent
   (2, 'VP Sales',                    1),     -- reports to CEO Office
   (3, 'VP Operations',               1),     -- reports to CEO Office
   (4, 'Northeast Sales',             2),     -- reports to VP Sales
   (5, 'Northwest Sales',             2),     -- reports to VP Sales
   (6, 'Infrastructure Operations',   3),     -- reports to VP Operations
   (7, 'Management Operations',       3);     -- reports to VP Operations

-- Traverse the org hierarchy UPWARD from 'Management Operations' (id=7)
-- to the CEO Office, showing the full chain of command.
-- A RECURSIVE CTE has two parts joined by UNION:
--   Anchor query    — the starting point (department id=7)
--   Recursive query — repeatedly joins back to the CTE itself,
--                     following parent_department_id upward each time
--                     until no more parents are found (NULL reached)
-- The traversal for id=7 looks like this:
--   Management Operations (7)
--        ↑
--   VP Operations (3)
--        ↑
--   CEO Office (1)

WITH RECURSIVE report_structure(id, department_name, parent_department_id) AS (
   -- Anchor: start at Management Operations
   SELECT id, department_name, parent_department_id
   FROM data_sci.org_structure
   WHERE id = 7                           -- starting point of the traversal

   UNION

   -- Recursive: keep joining to find the parent of the current row
   -- stops automatically when parent_department_id is NULL (top of tree)
   SELECT os.id, os.department_name, os.parent_department_id
   FROM data_sci.org_structure os
   JOIN report_structure rs
   ON rs.parent_department_id = os.id     -- climb up: match current parent to next row's id
)

SELECT * FROM report_structure;

-- Same recursive CTE but starting from 'Northeast Sales' (id=4).
-- Traversal looks like this:
--   Northeast Sales (4)
--        ↑
--   VP Sales (2)
--        ↑
--   CEO Office (1)

WITH RECURSIVE report_structure(id, department_name, parent_department_id) AS (
   -- Anchor: start at Northeast Sales
   SELECT id, department_name, parent_department_id
   FROM data_sci.org_structure
   WHERE id = 4                           -- starting point of the traversal

   UNION

   -- Recursive: climb up through parent departments until NULL reached
   SELECT os.id, os.department_name, os.parent_department_id
   FROM data_sci.org_structure os
   JOIN report_structure rs
   ON rs.parent_department_id = os.id     -- climb up: match current parent to next row's id
)

SELECT * FROM report_structure;

-- Calculate the total and average salary of employees in eastern regions.
-- The subquery in the WHERE clause finds all region IDs where the region
-- name contains 'east' (e.g. 'North East', 'South-East', 'East Midlands'),
-- and the outer query then filters employees to only those regions.
-- Note: this produces the same result as the CTE version seen earlier --
-- the CTE approach is generally preferred for readability when the 
-- subquery logic is complex or reused multiple times.
SELECT
   SUM(salary), -- total salary bill for eastern region employees
   ROUND(AVG(salary), 2) -- average salary rounded to 2 decimal places
FROM data_sci.employees e2
WHERE
   e2.region_id IN (
      SELECT id
      FROM data_sci.company_regions cr
      WHERE region_name LIKE '%east%'  -- % wildcard matches anything before or after 'east'
   )

-- Same query as before but rewritten using a CTE instead of an inline subquery.
-- The logic and result are identical -- the difference is purely stylistic.
-- CTE vs Subquery trade-offs:
-- CTE             — easier to read, reusable within the same query, easier to debug
-- Inline subquery — more compact, fine for simple one-off filters like this one

WITH east_regions AS (
   -- identify all region IDs where the name contains 'east'
   SELECT id
   FROM data_sci.company_regions cr
   WHERE region_name LIKE '%east%' -- matches 'North East', 'South-East', 'East Midlands' etc.
)

SELECT
   SUM(salary), -- total salary bill for eastern region employees
   ROUND(AVG(salary), 2) -- average salary rounded to 2 decimal places
FROM data_sci.employees e2
WHERE e2.region_id IN (SELECT id FROM east_regions) -- filter to eastern region employees only