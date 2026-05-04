create database cinema_management;
use cinema_management;

-- phần 1: tạo bảng

-- bảng movies
create table movies(
    movie_id varchar(5) primary key,
    title varchar(150) unique not null,
    genre varchar(50) not null,
    duration int not null check (duration > 0),
    ticket_price decimal(10,2) not null,
    status varchar(20) not null default 'coming soon',
    release_year int
);

-- bảng customers
create table customers(
    customer_id varchar(5) primary key,
    full_name varchar(100) not null,
    email varchar(100) unique not null,
    phone varchar(15) not null,
    customer_type varchar(50) not null
);

-- bảng bookings
create table bookings(
    booking_id int primary key auto_increment,
    movie_id varchar(5) not null,
    customer_id varchar(5) not null,
    booking_date date not null,
    seat_number varchar(10),
    foreign key (movie_id) references movies(movie_id),
    foreign key (customer_id) references customers(customer_id)
);

-- bảng payments
create table payments(
    payment_id int primary key auto_increment,
    booking_id int not null,
    amount decimal(10,2) not null,
    payment_method varchar(50) not null,
    foreign key (booking_id) references bookings(booking_id)
);

-- 2: insert dữ liệu

-- movies
insert into movies values
('V01','lật mặt 7','gia đình',138,100000.00,'showing',2024),
('V02','dune 2','hành động',166,120000.00,'ended',2024),
('V03','conan 27','hoạt hình',110,90000.00,'showing',2024),
('V04','mai','tâm lý',131,100000.00,'ended',2024),
('V05','joker 2','tâm lý',138,150000.00,'showing',2024);
-- customers
insert into customers values
('C01','phạm minh tuấn','tuan.pm@gmail.com','0912223344','vip'),
('C02','nguyễn thu thủy','thuy.nt@gmail.com','0987778899','standard'),
('C03','trần trung kiên','kien.tt@gmail.com','0944556677','student'),
('C04','hoàng bảo yến','yen.hb@gmail.com','0966112233','standard'),
('C05','ngô quang huy','huy.nq@gmail.com','0977889900','vip');
-- bookings
insert into bookings (booking_id,movie_id,customer_id,booking_date,seat_number) values
(1,'V01','C01','2025-11-10','A12'),
(2,'V03','C03','2025-11-12','B05'),
(3,'V05','C05','2025-11-15','F01'),
(4,'V01','C02','2025-12-01','A13'),
(5,'V03','C01','2025-12-05','C10'),
(6,'V05','C04','2025-12-10','G08');
-- payments
insert into payments (payment_id,booking_id,amount,payment_method) values
(1,1,100000.00,'ví điện tử'),
(2,2,90000.00,'tiền mặt'),
(3,3,150000.00,'thẻ');
-- phần 2: cập nhật/xóa

-- cập nhật customer_type của khách hàng 'C02' thành 'vip'
update customers
set customer_type = 'vip'
where customer_id = 'C02';

-- giảm giá vé đi 5% cho các phim thuộc thể loại 'tâm lý'
update movies
set ticket_price = ticket_price * 0.95
where genre = 'tâm lý';

-- xóa các thanh toán có số tiền nhỏ hơn 100000
delete from payments
where amount < 100000
  and payment_id > 0;
-- cập nhật status của các phim sản xuất trước năm 2024 thành 'ended'
update movies
set status = 'ended'
where release_year < 2024;
-- cập nhật seat_number thành 'S00' cho khách 'C01' mượn trong tháng 11/2025 mà chưa có số ghế
update bookings
set seat_number = 'S00'
where customer_id = 'C01'
  and month(booking_date) = 11
  and year(booking_date) = 2025
  and (seat_number is null or seat_number = '');
 -- phần 3 : truy vấn dữ liệu
 -- liệt kê từ 80 000 đến 120 000
 select movie_id , ticket_price 
 from movie 
 where ticket_price between 80000 and 120000;
-- fullname , email của khách họ nguyễn
select full_name , email
from customers 
where full_name like 'nguyễn%';
-- hiển thị title, genre, sắp xếp theo duration giảm dần
select title, genre, duration
from movies
order by duration desc;
-- lấy ra 3 bộ phim mới nhất (theo release_year)
select movie_id, title, release_year
from movies
order by release_year desc
limit 3;
-- hiển thị đơn đặt vé diễn ra trong tháng 11/2025
select booking_id, movie_id, customer_id, booking_date, seat_number
from bookings
where month(booking_date) = 11 and year(booking_date) = 2025;
-- tìm phim có tên bắt đầu bằng 'l' hoặc kết thúc bằng 'i'
select movie_id, title
from movies
where title like 'l%' or title like '%i';
-- lấy đơn đặt vé từ ngày '2025-11-01' đến '2025-12-15'
select booking_id, movie_id, customer_id, booking_date, seat_number
from bookings
where booking_date between '2025-11-01' and '2025-12-15';
-- sắp xếp danh sách khách hàng theo tên (a-z)
select customer_id, full_name, email, phone, customer_type
from customers
order by full_name asc;
-- nâng cao 
-- hiển thị thông tin đặt vé của khách hàng loại 'vip'
select b.booking_id, c.full_name, c.customer_type, m.title, b.booking_date, b.seat_number
from bookings b
join customers c on b.customer_id = c.customer_id
join movies m on b.movie_id = m.movie_id
where c.customer_type = 'vip';
-- thống kê mỗi thể loại có bao nhiêu bộ phim
select genre, count(*) as total_movies
from movies
group by genre;
-- liệt kê khách hàng và tổng số lần đặt vé (hiển thị cả người chưa đặt)
select c.customer_id, c.full_name, count(b.booking_id) as total_bookings
from customers c
left join bookings b on c.customer_id = b.customer_id
group by c.customer_id, c.full_name;

