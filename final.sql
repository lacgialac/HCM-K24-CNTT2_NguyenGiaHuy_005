-- mã đề: 005 

drop database if exists final;
create database final;
use final;

create table Students (
	student_id int primary key auto_increment,
    full_name varchar(50) not null,
    email varchar(100) not null unique,
    phone varchar(12) not null,
    balance decimal(10,2) default 0 
);

create table Student_Profiles (
	profile_id varchar(10) primary key,
    student_id int ,
    address varchar(255) not null,
    education_level varchar(50) not null,
    bio varchar (255) not null,
    
    constraint fk_stid 
		foreign key (student_id)
        references Students(student_id)
);

create table Courses (
	course_id int  auto_increment primary key ,
    course_name varchar(50) not null,
    price int not null check(price >=0),
    duration int not null,
    status varchar(10) not null
);

create table Enrollments (
	enrollment_id varchar(10) primary key,
    student_id int,
    course_id int,
    enrollment_date datetime default current_timestamp,
    status varchar(10) not null,
    
      constraint fk_Student_id 
		foreign key (student_id)
        references Students(student_id),
        
	  constraint fk_Cr_id 
		foreign key (course_id)
        references Courses(course_id)
    
);

create table Payments (
	payment_id varchar(10)  primary key not null,
    enrollment_id varchar(10),
    amount decimal(10,2),
    payment_date datetime default current_timestamp not null,
    payment_method varchar(50) not null,
    
	constraint fk_er
		foreign key (enrollment_id)
        references Enrollments(enrollment_id)
);


insert into Students (full_name,email,phone,balance)values
("Nguyen Van A", "anv@gmail.com","901111111","5000000"),
("Tran Thi B", "btt@yahoo.com","902222222","0"),
("Le Van C", "cle@gmail.com","903333333","1200000"),
("Pham Minh D", "dpham@hotmail.com","904444444","200000"),
("Hoang Anh E", "ehoang@gmail.com","905555555","10000000");

insert into Student_Profiles(profile_id,student_id,address,education_level,bio)values
("101", 1, "Ha Noi", "University","Yeu thich lap trinh"),
("102", 2, "Da Nang", "High School","Muon hoc thiet ke"),
("103", 3, "HCM", "Master","Chuyen gia du lieu"),
("104", 4, "Can tho", "College","Nguoi moi bat dau"),
("105", 5, "Hai Phong", "PhD","Nghien cuu sinh");

insert into Courses(course_name, price,duration ,status)values
("Fullstack Java", "2000000",40 ,"Active"),
("Python for Data Science", "1500000",30 ,"Active"),
("ReactJS Advanced", "1200000",20 ,"Inactive"),
("Graphic Design Basic", "800000",15 ,"Active"),
("MySQL Database Master", "500000",10 ,"Active");

insert into Enrollments values
("1001",1,1,"2023-10-15","Active"),
("1002",2,4,"2023-11-20","Active"),
("1003",1,2,"2024-01-05","Pending"),
("1004",3,5,"2023-12-12","Cancelled"),
("1005",4,1,"2024-01-18","Active");

insert into Payments values
("501","1001",2000000,"2023-10-15","Banking"),
("502","1002",800000,"2023-11-20","Credit Card"),
("503","1005",2000000,"2024-01-18","Wallet"),
("504","1004",500000,"2023-12-12","Banking"),
("505","1001",0,"2023-10-16","Voucher");


update Courses
set price = price * 1.1
where status = "Inactive";

delete from Enrollments
where status = "Cancelled"
and enrollment_date < '2024-01-01';

-- P1 truy vấn cơ bản 
-- C1
select  course_name, price, duration
from Courses
where price > 1000000 and duration > 30;

-- C2
select full_name, email
from Students
where email like "%@gmail.com" and balance > 500000;

-- C3
select *
from Courses
order by price desc
limit 4 offset 1;

-- P2 truy vấn nâng cao 

-- C4
select s.full_name, c.course_name, e.enrollment_date, e.status
from Students s
join Enrollments e on e.student_id = s.student_id
join Courses c on c.course_id = e.course_id
where e.status = "Active";

-- C5
select p.payment_method, SUM(p.amount) as  total_amount
from Payments p
join Enrollments e on e.enrollment_id = p.enrollment_id
group by  p.payment_method
having total_amount > 2000000;

-- C6
select course_name
from Courses
where course_id not in (
    select  distinct course_id
    from Enrollments
    where course_id is not null
);


-- P3 index và view 
-- C7
create index idx_student_email on Students(email);

-- C8
create or replace view vw_student_enrollments as 
select  
    s.student_id,
    s.full_name,
    COUNT(e.enrollment_id) as  total_courses
from Students s
join Enrollments e on e.student_id = s.student_id
where e.status = "Active"
group by  s.student_id, s.full_name;

select *from vw_student_enrollments;

-- P4 TRIGGER 
-- C9
delimiter $$
create trigger trg_after_payment_insert
after insert on Payments
for each row
begin
    update Enrollments
    set status = "Active"
    where enrollment_id = new.enrollment_id;
end $$
delimiter ;



drop trigger trg_after_payment_insert ;

-- C10
delimiter $$
create trigger  trg_prevent_duplicate_enrollment
before insert on  Enrollments
for each row
begin
    if exists(
        select 1
        from Enrollments
        where student_id = new.student_id
          and course_id = new.course_id
          and status in ("Pending","Active")  )then 
        signal  SQLstate  '45000'
        set  MESSAGe_text = 'Học viên đã đăng ký khóa học này rồi!';
    end if ;
end $$

 delimiter ;

drop trigger trg_prevent_duplicate_enrollment;



