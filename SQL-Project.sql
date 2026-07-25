CREATE DATABASE IF NOT EXISTS Employee_Management_System;
use Employee_Management_System;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
Job_ID INT PRIMARY KEY,
jobdept VARCHAR(50),
name VARCHAR(100),
description TEXT,
salaryrange VARCHAR(50)
);

-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
salary_ID INT PRIMARY KEY,
Job_ID INT,
amount DECIMAL(10,2),
annual DECIMAL(10,2),
bonus DECIMAL(10,2),
CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 3: Employee
CREATE TABLE Employee (
emp_ID INT PRIMARY KEY,
firstname VARCHAR(50),
lastname VARCHAR(50),
gender VARCHAR(10),
age INT,
contact_add VARCHAR(100),
emp_email VARCHAR(100) UNIQUE,
emp_pass VARCHAR(50),
Job_ID INT,
CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
REFERENCES JobDepartment(Job_ID)
ON DELETE SET NULL
ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
QualID INT PRIMARY KEY,
Emp_ID INT,
Position VARCHAR(50),
Requirements VARCHAR(255),
Date_In DATE,
CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
REFERENCES Employee(emp_ID)
ON DELETE CASCADE
ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
leave_ID INT PRIMARY KEY,
emp_ID INT,
date DATE,
reason TEXT,
CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
payroll_ID INT PRIMARY KEY,
emp_ID INT,
job_ID INT,
salary_ID INT,
leave_ID INT,
date DATE,
report TEXT,
total_amount DECIMAL(10,2),
CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES
SalaryBonus(salary_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
ON DELETE SET NULL ON UPDATE CASCADE
);


-- 1. EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
select count(emp_id) as total_employees
from employee;
  
  -- Which departments have the highest number of employees?
select jd.jobdept,COUNT(e.emp_ID) AS employee_count
from Employee as  e
join jobdepartment as jd ON e.Job_ID = jd.Job_ID
group by jd.jobdept order by employee_count ASC;

-- What is the average salary per department?
select j.jobdept, avg(p.total_amount) as avg_salary
from payroll  p
join jobdepartment  j ON p.Job_id = j.Job_id
group by j.jobdept;

-- Who are the top 5 highest-paid employees?
select e.emp_id,e.firstname,p.total_amount as salary
from employee as e
join payroll as p ON p.emp_id = e.emp_id
order by p.total_amount desc limit 5;

-- What is the total salary expenditure across the company?
select sum(total_amount) as salary_exp 
from payroll;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
select jobdept,count(name) as roles from jobdepartment
group by jobdept;

-- What is the average salary range per department?
select j.jobdept, avg(s.amount) as avg_salary
FROM salarybonus s
JOIN jobdepartment j ON s.job_id = j.job_id
GROUP BY j.jobdept;

-- Which job roles offer the highest salary?
select j.name, j.jobdept, max(p.total_amount) as highest_salary
from jobdepartment j
join employee e ON j.job_ID = e.job_ID
join payroll p ON e.emp_ID = p.emp_ID
group by j.job_ID, j.name, j.jobdept
order by highest_salary desc limit 5;

-- Which departments have the highest total salary allocation?
select j.jobdept, sum(amount) as total_salary_allocation
from salarybonus as s
join jobdepartment as j 
on j.job_id = s.job_id
group by j.jobdept
order by total_salary_allocation desc;


-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
select count(e.emp_id) as employee_with_qualifications
from employee as e
join qualification as q
on q.emp_id = e.emp_id;

-- Which positions require the most qualifications?
select position, count(*) as qualificationcount
from qualification
group by position order by qualificationcount desc;

-- Which employees have the highest number of qualifications?
select e.Emp_id, e.firstname, COUNT(q.QualID) AS qualificationcount
from employee e
join qualification q ON e.Emp_id = q.Emp_id
group by e.Emp_id, e.firstname
order by qualificationcount desc limit 5;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
select year(Date) as leaveyear, count( emp_id) as takingleave
from leaves group by year(date)
order by takingleave desc;

-- What is the average number of leave days taken by its employees per department?
WITH EmployeeLeaveDays AS ( select e.job_ID, l.Emp_ID, SUM(l.leave_id) AS TotalLeaveDays FROM Leaves l
JOIN Employee e ON l.Emp_ID = e.Emp_ID
GROUP BY e.job_id, l.Emp_ID )
SELECT d.jobdept, AVG(TotalLeaveDays * 1.0) AS AvgLeaveDaysPerEmployee
FROM EmployeeLeaveDays eld
JOIN JobDepartment d ON eld.job_id = d.job_ID
GROUP BY d.jobdept ORDER BY AvgLeaveDaysPerEmployee DESC;

-- Which employees have taken the most leaves?
select e.emp_id ,e.firstname, sum(l.leave_id) as leaves_taken
from leaves as l
join employee e on e.emp_id = l.leave_id
group by emp_id order by leaves_taken desc limit 1;
 
 -- What is the total number of leave days taken company-wide?
select count(leave_id) as total_leaves
from leaves;
 
 -- How do leave days correlate with payroll amounts?
SELECT e.emp_ID, CONCAT(e.firstname,' ',e.lastname) AS employee_name,
COUNT(l.Leave_ID) AS leave_days,p.total_amount FROM employee e
JOIN payroll p
on e.emp_ID = p.emp_ID
LEFT JOIN leaves l
on e.emp_ID = l.Emp_ID
group by e.emp_ID, employee_name, p.total_amount
order by total_amount desc;
 
-- 5. PAYROLL AND COMPENSATION ANALYSIS
--   What is the total monthly payroll processed?
select year(date) as payroll_year, month(date) as payroll_month,
sum(total_amount) as total_month_payroll
from payroll
group by year(date), month(date)
order by year(date), month(date);

-- What is the average bonus given per department?
select j.jobdept , avg(s.bonus) as average_bonus
from salarybonus as s 
join jobdepartment as j
on j.job_id = s.job_id
group by j.jobdept order by average_bonus asc;

-- Which department receives the highest total bonuses?
select j.jobdept, sum(s.bonus) as total_bonus
from salarybonus as s 
join jobdepartment as j
on j.job_id = s.job_id
group by j.jobdept 
order by total_bonus desc limit 5;

-- What is the average value of total_amount after considering leave deductions?
select avg( p.total_amount - (p.total_amount / 30) ) as avg_salary_afterdeduction
from payroll p
join leaves l
on p.emp_ID = l.Emp_ID;