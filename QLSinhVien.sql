CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

insert into Course values
('C00001','Database Systems',3),
('C00002','Web Development',4),
('C00003','Data Structures',3),
('C00004','Accounting Principles',2),
('C00005','Business Management',3);

insert into Course values
('S00001','C00001',8.5),
('S00001','C00002',9.0),
('S00002','C00001',7.5),
('S00002','C00003',8.0),
('S00003','C00005',8.8),
('S00004','C00004',7.0),
('S00005','C00001',9.5),
('S00005','C00002',8.7),
('S00006','C00005',7.9),
('S00007','C00004',8.2),
('S00008','C00001',6.5),
('S00008','C00003',7.8);

-- 1.
create view ViewStudentBasic as 
select s.StudentID, s.FullName, d.DeptName from Student s
join Department d on s.DeptID = d.DeptID;

-- 2.
create index idxFullName on Student(FullName);

-- 3.
delimiter //
create procedure GetStudentsIT()
begin 
	select s.StudentID, s.FullName,s.Gender,s.BirthDate, d.DeptName from Student s
    join Department d on s.DeptID = d.DeptID
    where DeptName = 'Information Technology';
end //

delimiter ;
drop procedure GetStudentsIT;
call GetStudentsIT();

-- 4.
-- a)
create view ViewStudentCountByDept as
select d.DeptName, count(StudentID) TotalStudents from Department d
left join Student s on s.DeptID = d.DeptID
group by d.DeptName;
-- b)
select * from ViewStudentCountByDept
where TotalStudents = (
	select max(TotalStudents) from ViewStudentCountByDept
)
-- 5.
delimiter //
create procedure GetTopScoreStudent(varCourseID VARCHAR(6))
begin
	select 
		s.StudentID,
        s.FullName,
        c.CourseName,
        e.Score
	from Enrollment e
	join Student s on e.StudentID = s.StudentID
	join Course c on e.CourseID = c.CourseID
	where e.CourseID = varCourseID
	and e.Score = (
		select max(Score)
        from Enrollment
        where CourseID = varCourseID
	);
end //
delimiter ;
call GetTopScoreStudent('C00001');

