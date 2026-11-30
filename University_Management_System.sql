-- University Management System
-- Database: MySQL 8.0+
-- Run this script in MySQL Workbench or another MySQL 8.0+ client.
-- For a clean rerun, uncomment the next two lines:
-- DROP DATABASE IF EXISTS UniversityDB;

CREATE DATABASE IF NOT EXISTS UniversityDB;
USE UniversityDB;

-- 1. TABLES

CREATE TABLE Departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    department_id INT NOT NULL,
    CONSTRAINT fk_students_department
        FOREIGN KEY (department_id)
        REFERENCES Departments(department_id)
);

CREATE TABLE Instructors (
    instructor_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    department_id INT NOT NULL,
    CONSTRAINT fk_instructors_department
        FOREIGN KEY (department_id)
        REFERENCES Departments(department_id)
);

CREATE TABLE Courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(120) NOT NULL,
    instructor_id INT NOT NULL,
    department_id INT NOT NULL,
    CONSTRAINT fk_courses_instructor
        FOREIGN KEY (instructor_id)
        REFERENCES Instructors(instructor_id),
    CONSTRAINT fk_courses_department
        FOREIGN KEY (department_id)
        REFERENCES Departments(department_id)
);

CREATE TABLE Enrollments (
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    grade DECIMAL(5,2),
    PRIMARY KEY (student_id, course_id),
    CONSTRAINT chk_grade CHECK (grade IS NULL OR (grade >= 0 AND grade <= 100)),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id)
        REFERENCES Students(student_id),
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (course_id)
        REFERENCES Courses(course_id)
);

-- 2. SAMPLE DATA

INSERT INTO Departments (department_id, department_name) VALUES
(1, 'Computer Science'),
(2, 'Business'),
(3, 'Engineering');

INSERT INTO Students (student_id, first_name, last_name, email, department_id) VALUES
(1, 'Ali', 'Mammadov', 'ali@gmail.com', 1),
(2, 'Aysel', 'Aliyeva', 'aysel@gmail.com', 2),
(3, 'Rashad', 'Hasanov', 'rashad@gmail.com', 1),
(4, 'Leyla', 'Huseynova', 'leyla@gmail.com', 3);

INSERT INTO Instructors (instructor_id, first_name, last_name, email, department_id) VALUES
(1, 'Rashid', 'Aliyev', 'rashid@gmail.com', 1),
(2, 'Nigar', 'Hasanli', 'nigar@gmail.com', 2),
(3, 'Kamran', 'Mammadov', 'kamran@gmail.com', 3);

INSERT INTO Courses (course_id, course_name, instructor_id, department_id) VALUES
(1, 'Database Systems', 1, 1),
(2, 'Business Management', 2, 2),
(3, 'Computer Programming', 1, 1),
(4, 'Engineering Basics', 3, 3);

INSERT INTO Enrollments (student_id, course_id, grade) VALUES
(1, 1, 90.00),
(1, 3, 85.00),
(2, 2, 88.00),
(3, 1, 75.00),
(3, 3, 92.00),
(4, 4, 95.00);

-- 3. READ (SELECT)

SELECT * FROM Students;
SELECT * FROM Instructors;
SELECT * FROM Courses;
SELECT * FROM Enrollments;

-- 4. CREATE (INSERT) - add a temporary student for CRUD demonstration

INSERT INTO Students (first_name, last_name, email, department_id)
VALUES ('Nigar', 'Karimova', 'nigar.karimova@gmail.com', 2);

-- 5. UPDATE - update the temporary student's email

UPDATE Students
SET email = 'nigar.karimova2026@gmail.com'
WHERE email = 'nigar.karimova@gmail.com';

-- 6. DELETE - remove the temporary student

DELETE FROM Students
WHERE email = 'nigar.karimova2026@gmail.com';

-- 7. JOIN - students, courses and grades

SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_name,
    e.grade
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
ORDER BY s.student_id, c.course_id;

-- 8. JOIN - courses and instructors

SELECT
    c.course_name,
    CONCAT(i.first_name, ' ', i.last_name) AS instructor_name,
    d.department_name
FROM Courses c
JOIN Instructors i ON c.instructor_id = i.instructor_id
JOIN Departments d ON c.department_id = d.department_id
ORDER BY c.course_id;

-- 9. AGGREGATION - average grade for each course

SELECT
    c.course_name,
    ROUND(AVG(e.grade), 2) AS average_grade
FROM Courses c
LEFT JOIN Enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
ORDER BY c.course_id;

-- 10. COUNT - number of students in each department

SELECT
    d.department_name,
    COUNT(s.student_id) AS student_count
FROM Departments d
LEFT JOIN Students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- 11. FILTER - grades higher than 85

SELECT
    s.first_name,
    s.last_name,
    c.course_name,
    e.grade
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE e.grade > 85
ORDER BY e.grade DESC;

-- 12. SUBQUERY - grades above the overall average

SELECT
    s.first_name,
    s.last_name,
    c.course_name,
    e.grade
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE e.grade > (SELECT AVG(grade) FROM Enrollments);

-- 13. HAVING - students enrolled in more than one course

SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    COUNT(e.course_id) AS courses_enrolled
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
GROUP BY s.student_id, s.first_name, s.last_name
HAVING COUNT(e.course_id) > 1;

-- 14. MAX - highest grade

SELECT MAX(grade) AS highest_grade
FROM Enrollments;

-- 15. INDEXES

CREATE INDEX idx_students_department
    ON Students(department_id);

CREATE INDEX idx_courses_instructor
    ON Courses(instructor_id);

CREATE INDEX idx_enrollments_course
    ON Enrollments(course_id);

-- 16. FINAL RECORD COUNTS

SELECT 'Students' AS table_name, COUNT(*) AS total_records FROM Students
UNION ALL
SELECT 'Instructors', COUNT(*) FROM Instructors
UNION ALL
SELECT 'Courses', COUNT(*) FROM Courses
UNION ALL
SELECT 'Enrollments', COUNT(*) FROM Enrollments;
