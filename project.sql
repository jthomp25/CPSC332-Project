-- CPSC 332 Fall 2026 Term Project
-- University database: MySQL 8+
-- All sample SSNs, campus IDs, names, and contact details below are fictional.

CREATE DATABASE IF NOT EXISTS university_project
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE university_project;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS Enrollment;
DROP TABLE IF EXISTS StudentMinor;
DROP TABLE IF EXISTS Section;
DROP TABLE IF EXISTS CoursePrerequisite;
DROP TABLE IF EXISTS Student;
DROP TABLE IF EXISTS Course;
DROP TABLE IF EXISTS Department;
DROP TABLE IF EXISTS ProfessorDegree;
DROP TABLE IF EXISTS Professor;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Professor: SSN is the primary key.
CREATE TABLE Professor (
    ssn CHAR(9) PRIMARY KEY,
    first_name VARCHAR(40) NOT NULL,
    last_name VARCHAR(40) NOT NULL,
    street_address VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state CHAR(2) NOT NULL,
    zip_code VARCHAR(10) NOT NULL,
    area_code CHAR(3) NOT NULL,
    phone_number CHAR(7) NOT NULL,
    sex VARCHAR(20),
    title VARCHAR(60) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    CHECK (salary >= 0)
) ENGINE=InnoDB;

-- A professor can have multiple degrees, so degrees are stored separately.
CREATE TABLE ProfessorDegree (
    ssn CHAR(9) NOT NULL,
    degree VARCHAR(80) NOT NULL,
    PRIMARY KEY (ssn, degree),
    CONSTRAINT fk_professordegree_professor
      FOREIGN KEY (ssn) REFERENCES Professor(ssn)
      ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Department (
    department_no INT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE,
    telephone VARCHAR(20) NOT NULL,
    office_location VARCHAR(80) NOT NULL,
    chairperson_ssn CHAR(9) NOT NULL,
    CONSTRAINT fk_department_chairperson
      FOREIGN KEY (chairperson_ssn) REFERENCES Professor(ssn)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Course (
    course_no VARCHAR(12) PRIMARY KEY,
    title VARCHAR(120) NOT NULL,
    textbook VARCHAR(160) NOT NULL,
    units DECIMAL(3,1) NOT NULL,
    department_no INT NOT NULL,
    CHECK (units > 0),
    CONSTRAINT fk_course_department
      FOREIGN KEY (department_no) REFERENCES Department(department_no)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- A course can have zero or many prerequisites; prerequisites are courses too.
CREATE TABLE CoursePrerequisite (
    course_no VARCHAR(12) NOT NULL,
    prerequisite_course_no VARCHAR(12) NOT NULL,
    PRIMARY KEY (course_no, prerequisite_course_no),
    CHECK (course_no <> prerequisite_course_no),
    CONSTRAINT fk_prereq_course
      FOREIGN KEY (course_no) REFERENCES Course(course_no)
      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_prereq_prerequisite
      FOREIGN KEY (prerequisite_course_no) REFERENCES Course(course_no)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Section (
    course_no VARCHAR(12) NOT NULL,
    section_no INT NOT NULL,
    classroom VARCHAR(30) NOT NULL,
    seats INT NOT NULL,
    meeting_days VARCHAR(20) NOT NULL,
    begin_time TIME NOT NULL,
    end_time TIME NOT NULL,
    professor_ssn CHAR(9) NOT NULL,
    PRIMARY KEY (course_no, section_no),
    CHECK (section_no > 0),
    CHECK (seats > 0),
    CHECK (end_time > begin_time),
    CONSTRAINT fk_section_course
      FOREIGN KEY (course_no) REFERENCES Course(course_no)
      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_section_professor
      FOREIGN KEY (professor_ssn) REFERENCES Professor(ssn)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Student (
    campus_id CHAR(9) PRIMARY KEY,
    first_name VARCHAR(40) NOT NULL,
    last_name VARCHAR(40) NOT NULL,
    street_address VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state CHAR(2) NOT NULL,
    zip_code VARCHAR(10) NOT NULL,
    area_code CHAR(3) NOT NULL,
    phone_number CHAR(7) NOT NULL,
    major_department_no INT NOT NULL,
    CONSTRAINT fk_student_major
      FOREIGN KEY (major_department_no) REFERENCES Department(department_no)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- A student may have multiple minors; major is stored on Student.
CREATE TABLE StudentMinor (
    campus_id CHAR(9) NOT NULL,
    department_no INT NOT NULL,
    PRIMARY KEY (campus_id, department_no),
    CONSTRAINT fk_studentminor_student
      FOREIGN KEY (campus_id) REFERENCES Student(campus_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_studentminor_department
      FOREIGN KEY (department_no) REFERENCES Department(department_no)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Section identity is the composite key (course_no, section_no).
CREATE TABLE Enrollment (
    campus_id CHAR(9) NOT NULL,
    course_no VARCHAR(12) NOT NULL,
    section_no INT NOT NULL,
    grade VARCHAR(2),
    PRIMARY KEY (campus_id, course_no, section_no),
    CONSTRAINT fk_enrollment_student
      FOREIGN KEY (campus_id) REFERENCES Student(campus_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enrollment_section
      FOREIGN KEY (course_no, section_no)
      REFERENCES Section(course_no, section_no)
      ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- SAMPLE DATA: at least 3 professors, 2 departments, 4 courses,
-- 6 sections, 8 students, and 20 enrollment records.
-- ----------------------------------------------------------------------

INSERT INTO Professor
(ssn, first_name, last_name, street_address, city, state, zip_code,
 area_code, phone_number, sex, title, salary)
VALUES
('111223333', 'Alex',  'Morgan', '100 College Ave', 'Fullerton', 'CA', '92831', '714', '5551001', 'Female', 'Professor',           125000.00),
('222334444', 'Jamie', 'Rivera', '200 Campus Dr',   'Fullerton', 'CA', '92832', '714', '5551002', 'Male', 'Associate Professor', 108000.00),
('333445555', 'Taylor','Kim',    '300 Scholar Ln',  'Anaheim',   'CA', '92805', '657', '5551003', 'Female', 'Assistant Professor',  95000.00);

INSERT INTO ProfessorDegree (ssn, degree) VALUES
('111223333', 'B.S. Computer Science'),
('111223333', 'M.S. Computer Science'),
('111223333', 'Ph.D. Computer Science'),
('222334444', 'B.S. Mathematics'),
('222334444', 'Ph.D. Mathematics'),
('333445555', 'B.S. Information Systems'),
('333445555', 'Ph.D. Computer Science');

INSERT INTO Department
(department_no, department_name, telephone, office_location, chairperson_ssn)
VALUES
(10, 'Computer Science', '714-555-2100', 'Engineering Building 1, Room 210', '111223333'),
(20, 'Mathematics',      '714-555-2200', 'Science Building, Room 220',   '222334444');

INSERT INTO Course (course_no, title, textbook, units, department_no) VALUES
('CPSC120', 'Introduction to Programming', 'Starting Out with Python', 3.0, 10),
('CPSC131', 'Data Structures', 'Data Structures and Algorithms in Java', 3.0, 10),
('CPSC332', 'File Structures and Database Systems', 'Database System Concepts', 3.0, 10),
('MATH150', 'Calculus I', 'Calculus: Early Transcendentals', 4.0, 20);

INSERT INTO CoursePrerequisite (course_no, prerequisite_course_no) VALUES
('CPSC131', 'CPSC120'),
('CPSC332', 'CPSC131');

INSERT INTO Section
(course_no, section_no, classroom, seats, meeting_days, begin_time, end_time, professor_ssn)
VALUES
('CPSC120', 1, 'CS-101', 30, 'MW',  '09:00:00', '10:15:00', '111223333'),
('CPSC131', 1, 'CS-205', 28, 'MW',  '10:30:00', '11:45:00', '333445555'),
('CPSC131', 2, 'CS-205', 28, 'TTH', '13:00:00', '14:15:00', '333445555'),
('CPSC332', 1, 'CS-310', 25, 'TTH', '09:00:00', '10:15:00', '111223333'),
('CPSC332', 2, 'CS-310', 25, 'MW',  '14:00:00', '15:15:00', '111223333'),
('MATH150', 1, 'MH-120', 35, 'MWF', '11:00:00', '11:50:00', '222334444');

INSERT INTO Student
(campus_id, first_name, last_name, street_address, city, state, zip_code,
 area_code, phone_number, major_department_no)
VALUES
('900000001', 'Sam',    'Adams',   '1 Student Way', 'Fullerton', 'CA', '92831', '714', '5552001', 10),
('900000002', 'Jordan', 'Baker',   '2 Student Way', 'Anaheim',   'CA', '92805', '657', '5552002', 10),
('900000003', 'Casey',  'Chen',    '3 Student Way', 'Brea',      'CA', '92821', '714', '5552003', 20),
('900000004', 'Riley',  'Diaz',    '4 Student Way', 'Fullerton', 'CA', '92831', '714', '5552004', 10),
('900000005', 'Avery',  'Evans',   '5 Student Way', 'Placentia', 'CA', '92870', '714', '5552005', 20),
('900000006', 'Quinn',  'Foster',  '6 Student Way', 'Orange',    'CA', '92866', '714', '5552006', 10),
('900000007', 'Drew',   'Garcia',  '7 Student Way', 'Anaheim',   'CA', '92805', '657', '5552007', 20),
('900000008', 'Kai',    'Hughes',  '8 Student Way', 'Fullerton', 'CA', '92831', '714', '5552008', 10);

INSERT INTO StudentMinor (campus_id, department_no) VALUES
('900000001', 20),
('900000003', 10),
('900000005', 10),
('900000007', 10);

-- Exactly 20 enrollment records across the six sections.
INSERT INTO Enrollment (campus_id, course_no, section_no, grade) VALUES
-- CPSC120-1: 4 students
('900000001', 'CPSC120', 1, 'A'),
('900000002', 'CPSC120', 1, 'B+'),
('900000003', 'CPSC120', 1, 'A-'),
('900000004', 'CPSC120', 1, 'B'),
-- CPSC131-1: 3 students
('900000001', 'CPSC131', 1, 'B+'),
('900000003', 'CPSC131', 1, 'A'),
('900000005', 'CPSC131', 1, 'B-'),
-- CPSC131-2: 3 students
('900000002', 'CPSC131', 2, 'A-'),
('900000004', 'CPSC131', 2, 'B'),
('900000006', 'CPSC131', 2, 'A'),
-- CPSC332-1: 4 students
('900000001', 'CPSC332', 1, 'A'),
('900000002', 'CPSC332', 1, 'B'),
('900000006', 'CPSC332', 1, 'B+'),
('900000008', 'CPSC332', 1, 'A-'),
-- CPSC332-2: 3 students
('900000003', 'CPSC332', 2, 'B+'),
('900000005', 'CPSC332', 2, 'A'),
('900000007', 'CPSC332', 2, 'B'),
-- MATH150-1: 3 students
('900000003', 'MATH150', 1, 'B'),
('900000005', 'MATH150', 1, 'A-'),
('900000007', 'MATH150', 1, 'C+');

-- ----------------------------------------------------------------------
-- REQUIRED APPLICATION QUERIES
-- These are parameterized examples. In PHP, use prepared statements
-- and bind the values supplied in the form fields.
-- ----------------------------------------------------------------------

-- Professor interface A: professor's classes, searched by SSN.
-- Replace ? with the professor SSN in a prepared statement.
SELECT c.course_no, c.title, s.section_no, s.classroom,
       s.meeting_days, s.begin_time, s.end_time
FROM Professor AS p
JOIN Section AS s ON s.professor_ssn = p.ssn
JOIN Course AS c ON c.course_no = s.course_no
WHERE p.ssn = ?
ORDER BY c.course_no, s.section_no;

-- Professor interface B: count students in each grade for a course section.
-- Replace the two ? parameters with course number and section number.
SELECT grade, COUNT(*) AS student_count
FROM Enrollment
WHERE course_no = ? AND section_no = ?
GROUP BY grade
ORDER BY grade;

-- Student interface A: all sections of a course and enrollment in each.
-- LEFT JOIN ensures sections with zero enrollments still appear.
SELECT c.course_no, c.title, s.section_no, s.classroom,
       s.meeting_days, s.begin_time, s.end_time,
       COUNT(e.campus_id) AS enrolled_count,
       s.seats
FROM Course AS c
JOIN Section AS s ON s.course_no = c.course_no
LEFT JOIN Enrollment AS e
  ON e.course_no = s.course_no AND e.section_no = s.section_no
WHERE c.course_no = ?
GROUP BY c.course_no, c.title, s.section_no, s.classroom,
         s.meeting_days, s.begin_time, s.end_time, s.seats
ORDER BY s.section_no;

-- Student interface B: courses taken and grades, searched by campus ID.
SELECT c.course_no, c.title, e.section_no, c.units, e.grade
FROM Enrollment AS e
JOIN Course AS c ON c.course_no = e.course_no
WHERE e.campus_id = ?
ORDER BY c.course_no, e.section_no;

-- Quick verification: these counts should meet or exceed the assignment minimums.
SELECT 'Students' AS record_type, COUNT(*) AS record_count FROM Student
UNION ALL
SELECT 'Departments', COUNT(*) FROM Department
UNION ALL
SELECT 'Professors', COUNT(*) FROM Professor
UNION ALL
SELECT 'Courses', COUNT(*) FROM Course
UNION ALL
SELECT 'Sections', COUNT(*) FROM Section
UNION ALL
SELECT 'Enrollment records', COUNT(*) FROM Enrollment;
