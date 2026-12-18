CREATE TABLE Professors
(
	Prof_SSN numeric(9) primary key,
	Prof_NAME varchar(20),
	Prof_STREET_ADDRESS varchar(20),
	Prof_CITY varchar(20),
	Prof_STATE char(2),
	Prof_ZIP_CODE varchar(10),
	Prof_AREA_CODE char(3),
	Prof_PHONE_NUMBER char(7),
	Prof_SEX enum('M','F'),
	Prof_TITLE varchar(20),
	Prof_SALARY numeric(9)
);


CREATE TABLE ProfessorDegrees
(
	Prof_SSN numeric(9),
	Prof_DEGREE varchar(20),
	primary key (Prof_SSN, Prof_DEGREE),
	foreign key (Prof_SSN) references Professors(Prof_SSN)
);


CREATE TABLE Departments
(
	Dept_NUMBER varchar(20) primary key,
	Dept_NAME varchar(20),
	Dept_PHONE_NUMBER char(10),
	Dept_OFFICE_LOCATION varchar(20),
	Dept_CHAIRPERSON numeric(9),
	foreign key (Dept_CHAIRPERSON) references Professors(Prof_SSN)
);


CREATE TABLE Courses
(
	Course_NUMBER varchar(20) primary key,
	Course_TITLE varchar(20),
	Course_TEXTBOOK varchar(20),
	Course_UNITS numeric(1),
	Dept_NUMBER varchar(20),
	foreign key (Dept_NUMBER) references Departments(Dept_NUMBER)
);


CREATE TABLE PreRequisites
(
	Course_NUMBER varchar(20),
	PreReq_Course_NUMBER varchar(20),
	primary key (Course_NUMBER, PreReq_Course_NUMBER),
	foreign key (Course_NUMBER) references Courses(Course_NUMBER),
	foreign key (PreReq_Course_NUMBER) references Courses(Course_NUMBER)
);


CREATE TABLE Sections
(
	Course_NUMBER varchar(20),
	Section_NUMBER varchar(20),
	Section_CLASSROOM varchar(20),
	Section_SEATS numeric(3),
	Section_DAYS varchar(10),
	Section_START_TIME varchar(10),
	Section_END_TIME varchar(10),
	Section_PROF numeric(9),
	primary key(Course_NUMBER, Section_NUMBER),
	foreign key (Course_NUMBER) references Courses(Course_NUMBER),
	foreign key (Section_PROF) references Professors(Prof_SSN)
);


CREATE TABLE Students
(
	Student_CWID varchar(10) primary key,
	Student_FNAME varchar(10),
	Student_LNAME varchar(10),
	Student_STREET_ADDRESS varchar(20),
	Student_CITY varchar(20),
	Student_STATE char(2),
	Student_ZIP_CODE varchar(10),
	Student_AREA_CODE char(3),
	Student_PHONE_NUMBER char(7),
	Student_MAJOR varchar(20),
	foreign key (Student_MAJOR) references Departments(Dept_NUMBER)
);


CREATE TABLE StudentMinors
(
	Student_CWID varchar(10),
	Dept_NUMBER varchar(20),
	primary key(Student_CWID, Dept_NUMBER),
	foreign key (Student_CWID) references Students(Student_CWID),
	foreign key (Dept_NUMBER) references Departments(Dept_NUMBER)
);


CREATE TABLE Enrollment
(
	CWID varchar(10),
	Course_NUMBER varchar(20),
	Section_NUMBER varchar(20),
	GRADE varchar(2),
	primary key (CWID, Course_NUMBER, Section_NUMBER),
	foreign key(CWID) references Students(Student_CWID),
	foreign key(Course_NUMBER, Section_NUMBER) references Sections(Course_NUMBER, Section_NUMBER)
);