/*
This data comes from a LinkedIn Learning training called Intermediate SQL for Data Scientists
This script refers to 2 out of 2 in the 'Basic Statistics with SQL' module
*/

/******************************************************************
--- Basic Aggregation Commands
*******************************************************************/

-- Retrieve all columns and rows from the employees table
SELECT * 
FROM data_sci.employees;

-- Retrieve the first 10 rows from the employees table
SELECT * 
FROM data_sci.employees
LIMIT 10;

-- Retrieve the last 10 rows from the employees table
SELECT * 
FROM data_sci.employees
ORDER BY id DESC
LIMIT 10;

-- Retrieve all employees belonging to region 2
SELECT * 
FROM data_sci.employees
WHERE region_id = 2;

-- Count the total number of employees
SELECT COUNT(*)
FROM data_sci.employees;

-- Get the total employee count along with the lowest and highest salaries
SELECT COUNT(*), MIN(salary), MAX(salary)
FROM data_sci.employees;

-- Get the total employee count and salary range for region 2 only
SELECT COUNT(*), MIN(salary), MAX(salary)
FROM data_sci.employees
WHERE region_id = 2;

-- Get the total employee count along with the lowest and highest employee IDs
SELECT COUNT(*), MIN(id), MAX(id)
FROM data_sci.employees;

/******************************************************************
--- Other Aggregates: Average, Variance and Standard Deviation
*******************************************************************/

-- Calculate the total salary across all employees
SELECT SUM(salary) 
FROM data_sci.employees;

-- Calculate the total salary bill broken down by department
SELECT department_id, SUM(salary) 
FROM data_sci.employees
GROUP BY department_id ORDER BY sum ASC;

-- Add average salary per department alongside the total
SELECT department_id, SUM(salary), AVG(salary) 
FROM data_sci.employees
GROUP BY department_id;

-- Round the average salary to 2 decimal places for readability
SELECT department_id, SUM(salary), ROUND(AVG(salary), 2) 
FROM data_sci.employees
GROUP BY department_id;

-- Add population variance to measure salary spread per department
-- Note: VAR_POP = population variance (use VAR_SAMP if data is a sample)
SELECT department_id, SUM(salary), ROUND(AVG(salary), 2), VAR_POP(salary) 
FROM data_sci.employees
GROUP BY department_id;

-- Add population standard deviation (square root of variance, same unit as salary)
SELECT department_id, SUM(salary), ROUND(AVG(salary), 2), VAR_POP(salary), STDDEV_POP(salary) 
FROM data_sci.employees 
GROUP BY department_id;

-- Round standard deviation to 2 decimal places for readability
-- Reminder: ~68% of salaries fall within 1 std dev of the mean,
--           ~95% fall within 2 std devs (normal distribution rule)
SELECT department_id, SUM(salary), ROUND(AVG(salary), 2), VAR_POP(salary), ROUND(STDDEV_POP(salary), 2) 
FROM data_sci.employees
GROUP BY department_id;

-- Retrieve last name, department and salary for the employee named 'Boyd'
-- Note: string matching is case-sensitive in most databases, 
--       ensure consistent casing
SELECT last_name, department_id, salary 
FROM data_sci.employees
WHERE last_name = 'boyd';

-- Retrieve employees whose last name starts with 'b'
-- % is a wildcard meaning "any characters after b"
SELECT last_name, department_id, salary 
FROM data_sci.employees
WHERE last_name LIKE 'b%';

-- Retrieve employees whose last name starts with 'b' and ends with 'd'
-- % matches any characters in between
SELECT last_name, department_id, salary 
FROM data_sci.employees
WHERE last_name LIKE 'b%d';

-- Retrieve employees whose last name starts with 'bo' OR who earn over 100,000
-- Note: OR will return a row if either condition is true
SELECT last_name, department_id, salary 
FROM data_sci.employees
WHERE last_name LIKE 'bo%'
OR salary > 100000;

-- Total salary expenditure per department, considering only employees
-- who earn above 100,000. Useful for identifying high-earner salary 
-- costs broken down by department.
SELECT department_id, SUM(salary) 
FROM data_sci.employees
WHERE salary > 100000
GROUP BY department_id;

-- Join employees with company_regions to enrich employee data with region details
SELECT * 
FROM data_sci.employees
JOIN data_sci.company_regions
ON employees.region_id = company_regions.id;

-- Improved version of the above:
-- Uses table aliases (e, cr) for brevity and selects only relevant region columns
-- rather than returning all columns from both tables with SELECT *
-- The e is just a nickname (called an alias) for the table data_sci.employees. 
-- You're essentially saying "for this query, I want to refer to the employees table simply as e".
SELECT e.*, cr.region_name, cr.country_name 
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id;

-- Filter the joined result to return only employees based in Canada
SELECT e.*, cr.region_name, cr.country_name 
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
WHERE cr.country_name = 'canada';

-- Selective column version: returns only the most relevant employee fields
-- alongside their region and country, avoiding unnecessary columns
SELECT
   e.last_name,
   e.email,
   e.start_date,
   e.salary,
   e.job_title,
   cr.region_name, 
   cr.country_name
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id;

-- Duplicate of the Canada filter query above (third query)
-- Consider removing or extending with additional filters to justify keeping it
SELECT e.*, cr.region_name, cr.country_name
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
WHERE cr.country_name = 'canada';

-- Retrieve the last name, email and department name for employees
-- earning above 120,000. Joins employees with company_departments
-- to resolve the department_id foreign key into a readable department name.
SELECT
  e.last_name,
  e.email,
  cd.department_name
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
WHERE salary > 120000;