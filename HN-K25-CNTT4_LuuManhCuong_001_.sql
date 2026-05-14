create database Freight_transport_db;
use Freight_transport_db;

 drop database Freight_transport_db;

-- 1.1. Thiết kế bảng

create table Shippers (
Driver_ID int primary key,
Full_Name varchar(100) not null,
Phone_Number varchar(20) unique,
License_Type varchar(30) ,
Rating decimal(2,1) check (Rating between 0 and 5) default 5 
);

create table Vehicle_Details (
Vehicle_ID int primary key,
Driver_ID int ,
License_Plate varchar(20) unique,
Vehicle_Type varchar (30), 
Max_Payload int check (Max_Payload > 0 ) ,
foreign key (Driver_ID) references Shippers(Driver_ID)
);

create table Shipments (
Shipment_ID int primary key ,
Product_Name varchar(200) ,
Actual_Weight decimal(10,2) check (Actual_Weight > 0),
Shipment_Value decimal(15,2) ,
Shipment_Status varchar(30) 
);

create table Delivery_Orders (
Order_ID int primary key,
Shipment_ID int,
Driver_ID int ,
Vehicle_ID int,
Assigned_Time datetime default current_timestamp,
Shipping_Fee decimal(10,2),
Order_Status varchar(30),
foreign key (Shipment_ID) references Shipments(Shipment_ID),
foreign key (Driver_ID) references Shippers(Driver_ID),
foreign key (Vehicle_ID) references Vehicle_Details(Vehicle_ID)
);

create table Delivery_Log (
Log_ID int primary key,
Order_ID int,
Current_Location varchar(225),
Log_Time datetime,
Note varchar(225),
foreign key (Order_ID) references Delivery_Orders(Order_ID)
);

-- 1.2 Thao tác dữ liệu DML

insert into Shippers(Driver_ID,Full_Name,Phone_Number,License_Type,Rating) 
values 
(1,'Nguyen Van An','0901234567','C',4.8),
(2,'Tran Thi Binh','0912345678','A2',5.0),
(3,'Le Hoang Nam','0983456789','FC',4.2),
(4,'Pham Minh Duc','0354567890','B24',4.9),
(5,'Hoang Quoc Viet','0775678901','C',4.7);

insert into Vehicle_Details( Vehicle_ID,Driver_ID,License_Plate,Vehicle_Type,Max_Payload) 
values 
(101,1,'29C-123.45','Tải',3500),
(102,2,'59A-888.88','Xe máy',500),
(103,3,'15R-999.99','Container',32000),
(104,4,'30F-111.22','Tải',1500),
(105,5,'43C-444.55','Tải',5000);

insert into Shipments( Shipment_ID,Product_Name,Actual_Weight,Shipment_Value,Shipment_Status) 
values 
(5001,'Smart TV Samsung 55 inch',25.5,15000000,'In Transit'),
(5002,'Laptop Dell XPS',2.0,35000000,'Delivered'),
(5003,'Máy nén khí công nghiệp',450.0,120000000,'In Transit'),
(5004,'Thùng trái cây nhập khẩu',115.0,2500000,'Returned'),
(5005,'Máy giặt LG Inverter',70.0,9500000,'In Transit');

insert into Delivery_Orders( Order_ID,Shipment_ID,Driver_ID,Vehicle_ID,Assigned_Time,Shipping_Fee,Order_Status) 
values 
(9001,5001,1,101,'2024-05-20 08:00:00',2000000,'Processing'),
(9002,5002,2,102, '2024-05-20 09:30:00',3500000,'Finished'),
(9003,5003,3,103,'2024-05-20 10:15:00',2500000,'Processing'),
(9004,5004,5,104,'2024-05-21 07:00:00',1500000,'Finished'),
(9005,5005,4,105,'2024-05-21 08:45:00',2500000,'Pending');

insert into Delivery_Log( Log_ID,Order_ID,Current_Location,Log_Time,Note) 
values 
(1,9001,'Kho tổng (Hà Nội)',		'2024-05-20 08:15:00','Rời kho'),
(2,9001,'Trạm thu phí Phủ Lý',		'2024-05-20 10:00:00','Đang giao'),
(3,9002,'Quận 1, TP.HCM',			'2024-05-20 10:30:00','Đã đến điểm đích'),
(4,9003,'Cảng Hải Phòng',			'2024-05-21 11:00:00','Rời kho'),
(5,9004,'Kho hoàn hàng (Đà Nẵng)',	'2024-05-21 14:00:00','Đã nhập kho trả hàng');

-- Yêu cầu thao tác dữ liệu
-- 1  Tăng phí vận chuyển thêm 10% cho tất cả  ( phiếu điều phối ) Delivery_Orders :
-- có trạng thái 'Finished'      Order_Status = 'Finished' 
-- và có (trọng lượng hàng hóa) Shipments lớn hơn 100kg   

update Delivery_Orders 
set Shipping_Fee = Shipping_Fee * 1.1
where Order_Status = 'Finished' 
	-- and Shipments.Actual_Weight > 100 
        ;
-- 2
delete from Delivery_Log 
where Current_Location < '2024-05-21 00:00:00';
select * from Delivery_Log;

--  TRUY VẤN DỮ LIỆU CƠ BẢN
-- 1
select License_Plate ,Vehicle_Type ,Max_Payload
from Vehicle_Details
where Max_Payload > 5000 or Vehicle_Type ='Container';

-- 2 
select Full_Name ,Phone_Number 
from Shippers
where (Rating between 4.5 and 5.0 ) and Phone_Number like'090%';

-- 3
select *
from Shipments 
order by Shipment_Value desc
limit 2 offset 2;

--  TRUY VẤN DỮ LIỆU NÂNG CAO
-- 1 
select Full_Name,
		sm(Shipment_ID) ,
		Product_Name,
		Shipping_Fee,
		Assigned_Time
from Shipments sm
join Shippers sp on sp.Driver_ID = sm.Driver_ID
join Delivery_Orders on Delivery_Orders.Order_ID = Shipments.Order_ID;

-- 2
select Driver_ID, sum(Shipping_Fee) as total_fee
from Delivery_Orders 
group by Driver_ID 
having sum(Shipping_Fee) > 3000000;
-- 3 
select * 
from Shippers
order by rating desc
limit 1;

-- INDEX VÀ VIEW
-- 1
create index idx_shipment_status_value 
on Shipments (Shipment_Status, Shipment_Value);
	
-- 2
create view vw_driver_performance as 
	select Full_Name, 
			count(Shipment_ID) as Shipment_count,
			sum(Shipping_Fee) as total_fee
	from shippers
	join Delivery_Orders on shippers.driver_ID = Delivery_Orders.driver_ID 
	group by Full_Name;
select * from vw_driver_performance;
