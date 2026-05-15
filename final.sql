drop database if exists rikkei_hospital_db;
-- phần 1 
create database rikkei_hospital_db;
use rikkei_hospital_db;

create table patients(
	patient_id int primary key not null,
    full_name varchar(100) not null,
    phone_number varchar(20) unique not null,
    gender varchar(6) not null,
    date_of_birth date
);

create table doctors(
	doctor_id int primary key not null,
    full_name varchar(100) not null,
    speciality varchar(100) not null,
    phone_number varchar(20) unique not null,
    rating decimal(2,1) default 5.0
);

create table appointments(
	appointment_id int primary key not null,
    patient_id int,
    doctor_id int, 
    appointment_time datetime not null,
    fee decimal(10,2) check(fee > 0),
    status enum('Booked', 'Completed', 'Cancelled'),
    foreign key(patient_id) references patients(patient_id),
    foreign key(doctor_id) references doctors(doctor_id)
);

create table medical_records(
	record_id int primary key not null,
    appointment_id int,
    symptoms varchar(255) not null,
    diagnosis varchar(255) not null,
    prescription varchar(255) not null,
    record_date datetime default current_timestamp,
    foreign key(appointment_id) references appointments(appointment_id)
);

create table visit_log(
	log_id int primary key not null,
    record_id int,
    doctor_id int,
    log_time datetime not null,
    note varchar(255) not null,
    foreign key(record_id) references medical_records(record_id),
    foreign key(doctor_id) references doctors(doctor_id)
);

-- phần 2
-- câu 1 
insert into patients values
(1, 'Nguyen Thi Lan', '0901234567', 'Female', '1999-3-12'),
(2, 'Tran Van Minh', '0902345678', 'Male', '1996-11-25'),
(3, 'Le Hoai Phuong', '0913456789', 'Female', '2001-07-08'),
(4, 'Pham Duc Anh', '0984567890', 'Male', '1998-01-19'),
(5, 'Hoang Ngoc Mai', '0975678901', 'Female', '2000-09-30');

insert into doctors values
(1, 'BS. Nguyen Van Hai', 'Noi', '0931112223', 4.8),
(2, 'BS. Tran Thu Ha', 'Nhi', '0932223334', 5),
(3, 'BS. Le Quoc Tuan', 'Ngoai', '0933334445', 4.6),
(4, 'BS. Pham Minh Chau', 'Da lieu', '0934445556', 4.9),
(5, 'BS. Hoang Gia Bao', 'Tim mach', '0935556667', 4.7);

insert into appointments values
(7001, 1, 1, '2024-05-20 8:00', 200000 , 'Booked'),
(7002, 2, 2, '2024-05-20 9:30', 250000, 'Completed'),
(7003, 3, 3, '2024-05-20 10:15', 300000, 'Booked'),
(7004, 4, 5, '2024-05-21 7:00', 350000, 'Completed'),
(7005, 5, 4, '2024-05-21 8:45', 220000, 'Cancelled');

insert into medical_records values
(8001, 7002, 'Sốt cao, ho', 'Viêm họng', 'Paracetamol + siro ho', '2024-05-20 10:00'),
(8002, 7004, 'Đau ngực nhẹ', 'Theo dõi tim mạch', 'Vitamin + tái khám', '2024-05-21 8:00'),
(8003, 7001, 'Đau bụng', 'Rối loạn tiêu hóa', 'Men tiêu hóa', '2024-05-20 9:00'),
(8004, 7003, 'Đau vai gáy', 'Căng cơ', 'Giảm đau + nghỉ ngơi', '2024-05-20 11:00'),
(8005, 7005, 'Ngứa da', 'Dị ứng', 'Thuốc bôi ngoài da', '2024-05-21 9:00');

insert into visit_log values
(1, 8003, 1, '2024-05-20 9:05', 'Đã khám lần đầu'),
(2, 8001, 2, '2024-05-20 10:05', 'Hoàn tất khám'),
(3, 8004, 3, '2024-05-20 11:10', 'Tư vấn vật lý trị liệu'),
(4, 8002, 5, '2024-05-21 8:10', 'Hướng dẫn tái khám'),
(5, 8005, 4, '2024-05-21 9:05', 'Bệnh nhân hủy hẹn');

-- câu 2
create or replace view vw_update_fee as
select appointment_id, p.full_name,p.date_of_birth ,fee, status from patients p
join appointments a on a.patient_id = p.patient_id;

update vw_update_fee
set fee = fee * 1.1 where status = 'Completed' and date_of_birth < '2000-01-01';
select * from vw_update_fee;

delete from visit_log
where log_time < '2024-05-20';

-- phần 3
-- câu 1
select full_name, speciality, rating from doctors
where rating > 4.7 or speciality = 'Nhi';

-- câu 2
select full_name, phone_number from patients
where date_of_birth between '1998-01-01' and '2001-12-31' and phone_number like '090%';

-- câu 3
select appointment_id, appointment_time, fee from appointments
order by fee desc
limit 2 offset 2;

-- phần 4
-- câu 1
select p.full_name, d.full_name, d.speciality, a.fee, v.log_time from patients p
join appointments a on p.patient_id = a.patient_id
join medical_records m on m.appointment_id = a.appointment_id
join doctors d on a.doctor_id = d.doctor_id
join visit_log v on v.doctor_id = d.doctor_id;

-- câu 2
select d.full_name, sum(a.fee) as 'Tổng phí khám', a.status from doctors d
join appointments a on d.doctor_id = a.doctor_id
group by d.full_name, a.status
having a.status = 'Completed' and sum(a.fee) > 500000;

-- câu 3 
select doctor_id, full_name, rating from doctors
order by rating desc;

-- phần 5
-- câu 1 
create index idx_appointments
on appointments(fee,status);

-- câu 2
create or replace view vw_doctors as
select d.full_name, count(a.appointment_id) as 'Tổng phiếu hẹn',sum(a.fee) as 'Tổng doanh thu phí', a.status from doctors d
join appointments a on a.doctor_id = d.doctor_id
group by d.full_name, a.status
having a.status != 'Cancelled';

select * from vw_doctors;

-- phần 6
-- câu 1
delimiter //
create trigger tg_status
after update on appointments
for each row
begin
	if old.status = 'Completed' then
		insert into visit_log(new.log_id, doctor_id, log_time, note) values 
			(new.appointment_id, doctor_id, now(), 'Visit completed');
end //
delimiter ; 

-- phần 7
-- câu 1
delimiter //
create procedure sp_fee_total(
	in p_doctor_id int,
    out p_message varchar(200)
)
begin
	declare tong_phi decimal(4,2);
    select doctor_id, sum(fee) into tong_phi from appointments
    where status != 'Completed'
    group by doctor_id;
    if sum(fee) > 1000000 then
		set p_message = 'High revenue';
	elseif sum(fee) = 1000000 then
		set p_message = 'Target met';
	else
		set p_message = 'Normal';
	end if;
end //
delimiter ;

select @p_message = '';
call sp_fee_total(1, @p_message);

















