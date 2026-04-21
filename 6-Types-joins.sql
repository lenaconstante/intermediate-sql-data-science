/*
This data comes from a LinkedIn Learning training called Intermediate SQL for Data Scientists
This script refers to the 'Types of joins' module
*/

/******************************************************************
--- Types of joins
*******************************************************************/

-- Return only employees who have a matching region in company_regions.
-- INNER JOIN excludes any rows that don't match on both sides --
-- employees with no region_id and regions with no employees are both dropped.
SELECT
 e.*,
 cr.*
FROM data_sci.employees e
INNER JOIN data_sci.company_regions cr 
ON e.region_id = cr.id

-- Add a new region 'london' that has no employees assigned to it yet.
-- This sets up the following queries to demonstrate how different
-- JOIN types handle unmatched rows.
-- COMMIT makes the insert permanent.
INSERT INTO data_sci.company_regions VALUES (8, 'london', 'uk');
COMMIT;

-- Return ALL regions, including london which has no employees yet.
-- RIGHT OUTER JOIN keeps every row from the RIGHT table (company_regions)
-- even if there is no matching employee. Missing employee columns show as NULL.
-- e.g:
-- | employee columns | region_name |
-- | Smith ...        | North East  |  <- matched
-- | NULL ...         | london      |  <- no employees in london yet, still shown
SELECT
   e.*,
   cr.*
FROM data_sci.employees e
RIGHT OUTER JOIN data_sci.company_regions cr
ON e.region_id = cr.id

-- Return ALL employees, even if their region_id doesn't match any region.
-- LEFT OUTER JOIN keeps every row from the LEFT table (employees)
-- even if there is no matching region. Missing region columns show as NULL.
-- e.g:
-- | last_name | region columns |
-- | Smith     | North East ... |  <- matched
-- | Jones     | NULL ...       |  <- employee has no matching region
SELECT
   e.*,
   cr.*
FROM data_sci.employees e
LEFT OUTER JOIN data_sci.company_regions cr
ON e.region_id = cr.id

-- Return ALL rows from BOTH tables regardless of whether they match.
-- FULL OUTER JOIN combines LEFT and RIGHT joins --
-- unmatched employees show NULL for region columns,
-- unmatched regions (like london) show NULL for employee columns.
-- e.g:
-- | last_name | region_name |
-- | Smith     | North East  |  <- matched
-- | Jones     | NULL        |  <- employee with no region
-- | NULL      | london      |  <- region with no employees
SELECT
   e.*,
   cr.*
FROM data_sci.employees e
FULL OUTER JOIN data_sci.company_regions cr
ON e.region_id = cr.id