/*
1. Liệt kê thông tin mã nhân viên, họ tên, tuổi, quê quán, số điện thoại, hệ số lương, 
lương (=HSL * 1500000)
2. Liệt kê các nhân viên cùng quê Hà Nội
3. Liệt kê các mặt hàng của cùng nhà cung cấp có mã ‘0001’
4. Tạo view doanh thu theo từng hóa đơn của tháng 11 năm 2021
5. Tạo view doanh thu theo mỗi khách hàng trong năm 2021
6. Tạo view liệt kê số tiền phải trả cho mỗi nhà cung cấp trong năm 2021
7. Tạo view số lượng nhập và bán ứng với mỗi sản phẩm trong năm 2021
*/
/*
1. Cho biết tổng số tiền của một hóa đơn nào đó theo mã hóa đơn
2. Cho biết tổng số hóa đơn đã lập được trong một tháng của một năm nào đó
3. Cho biết tổng số hóa đơn đã lập và tổng doanh thu đã bán hàng của một nhân 
viên trong một năm nào đó dựa vào mã nhân viên
4. Cho biết tổng số lượng đã nhập và tổng số tiền đã nhập của một mặt hàng nào 
đó trong một năm nào đó dựa vào mã hàng hóa nào đó
5. Tính tổng số tiền thu được của từng hóa đơn
6. Tính tổng số lượng và tổng số tiền đã bán được của từng hàng hóa
7. Tính tổng số lượng và tổng số tiền đã nhập của từng hàng hóa
8. Tính tổng số hóa đơn đã lập trong từng tháng của năm 2015*/
--1
use QLDonDatHang
go
create view cau1
as
	select MaNV,HoTen,QueQuan,SDT,YEAR(getdate())-YEAR(NgaySinh) as Tuoi, HSL, cast(HSL as real) * 1500000 as Luong from NHANVIEN

select * from cau1
drop view cau1
--2
create view cau2
as
	select * from NHANVIEN 
	where QueQuan like N'%Hà Nội%'
select * from cau2
drop view cau2
--3
create view cau3 
as 
select hh.MaHH,TenHH,HangSX,DacDiem,GiaBan from HANGHOA hh join CT_PHIEUNHAP ctn on ctn.MaHH = hh.MaHH join PHIEUNHAP pn on pn.MaPN = ctn.MaPN
where MaNCC = '0001'

select * from cau3
--4
create view cau4
as
	select hd.MaHD, SUM(SL * GiaBan) as DoanhThu from HANGHOA hh join CT_HOADON ctd on hh.MaHH = ctd.MaHH join HOADON hd on ctd.MaHD=hd.MaHD
	where MONTH(NgayLap) = '3' and YEAR(NgayLap) = '2015'
	group by hd.MaHD
select * from cau4
drop view cau4
--5
create view cau5
as
	select kh.MaKH, SUM(SL*GiaBan) as DoanhThu from KHACHHANG kh join HOADON hd on kh.MaKH = hd.MaKH join CT_HOADON ctd on ctd.MaHD = hd.MaHD 
	join HANGHOA hh on hh.MaHH = ctd.MaHH
	where YEAR(NgayLap) = '2015'
	group by kh.MaKH
select * from cau5
drop view cau5
--6
create view cau6
as
	select ncc.MaNCC,SUM(SL * GiaMua) as DoanhThu from CT_PHIEUNHAP ctn join PHIEUNHAP pn on ctn.MaPN = pn.MaPN join NHACUNGCAP ncc on ncc.MaNCC = pn.MaNCC
	where YEAR(NgayLap) = '2015'
	group by ncc.MaNCC
select * from cau6
drop view cau6
--7
create view cau7
as
	select hh.MaHH, ctn.SL as SLNhap,ctd.SL as SLBan from PHIEUNHAP pn join CT_PHIEUNHAP ctn on pn.MaPN = ctn.MaPN
			join HANGHOA hh on hh.MaHH = ctn.MaHH 
			join CT_HOADON ctd on ctd.MaHH = hh.MaHH
			join HOADON hd on hd.MaHD = ctd.MaHD
	where YEAR(pn.NgayLap) = '2015' and YEAR(hd.NgayLap) = '2015'
	group by hh.MaHH,ctn.SL,ctd.SL
select * from cau7
drop view cau7

--bai2
--1
create procedure cau11 @mahd nvarchar(10), @tong money output
as
begin	
	select @mahd = MaHD, @tong= SL * GiaBan  from HANGHOA hh join CT_HOADON ctd on hh.MaHH = ctd.MaHH
	where @mahd = MaHD
end

declare @tong money
exec cau11'0001',@tong = @tong output
print @tong
--2
create procedure cau22 @thang int, @nam int, @tien money output
as
begin
	select COUNT(hd.MaHD) as TongHD from CT_HOADON ctd join HOADON hd on ctd.MaHD = hd.MaHD
	where @thang = MONTH(NgayLap) and @nam = YEAR(NgayLap)
end
 declare @tien money
 exec cau22 @thang=03,@nam=2015,@tien = @tien output
 print @tien
 --3
create procedure cau33 @manv nvarchar(10),@nam int,@tong1 int output,@tien money output
 as
 begin
	select @manv = MaNV,@tong1 = COUNT(hd.MaHD), @tien = SUM(SL * GiaBan) from HOADON hd join CT_HOADON ctd on ctd.MaHD = hd.MaHD join HANGHOA hh on hh.MaHH = ctd.MaHH
	where @manv = MaNV and @nam = YEAR(NgayLap)
	group by MaNV
end
declare @tong1 int, @tien money
exec cau33 @manv='0001',@nam = 2015, @tong1 = @tong1 output,@tien = @tien output
print @tong1
print @tien
--4
create procedure cau44 @nam int, @mahh nvarchar(10), @sln int output, @tien money output
as
begin 
	select @sln =SUM(SL), @tien= SUM(SL*GiaBan) from PHIEUNHAP pn join CT_PHIEUNHAP ctn on pn.MaPN = ctn.MaPN join HANGHOA hh on hh.MaHH = ctn.MaHH
	where @nam = YEAR(NgayLap) and @mahh = hh.MaHH
	group by hh.MaHH
end
declare @sln int,@tien money
exec cau44 @mahh='0001',@nam = 2015, @sln = @sln output,@tien = @tien output
print @sln
print @tien
--5 
create procedure cau55 @mahd nvarchar(10), @tien money output
as 
begin
	select @mahd = MaHD,@tien = SUM(SL * GiaBan) from HANGHOA hh join CT_HOADON ctd on hh.MaHH = ctd.MaHH
	where @mahd = MaHD
	group by MaHD
end 

declare @tien money
exec cau55 @mahd='0002',@tien = @tien output
print @tien
drop procedure cau55
--cau6
create procedure cau66 @mahh nvarchar(10),@tsl int output,@tien money output
as
begin
	select 