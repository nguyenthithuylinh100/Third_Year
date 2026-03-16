--Bai1
--1. Tạo View danh sách sinh viên, gồm các thông tin sau: Mã sinh viên, Họ sinh viên, Tên sinh viên, Học bổng.
create view DSSV
as
select MaSV, HoSV,TenSV,HocBong from [dbo].DSSinhVien
select * from DSSV
--2. Tạo view Liệt kê các sinh viên có học bổng từ 150,000 trở lên và sinh ở Hà Nội, gồm các thông tin: Họ tên sinh viên, Mã khoa, Nơi sinh, Học bổng.
create view DS2
as
select HoSV,MaKhoa,NoiSinh,HocBong from [dbo].DSSinhVien
where HocBong >= 150000 and NoiSinh = N'Hà Nội'
select * from DS2

--3
create view DS3
as
select HoSV,TenSV, YEAR(Getdate())-YEAR(NgaySinh) as Tuoi, TenKhoa from [dbo].DMKhoa k join [dbo].DSSinhVien sv on k.MaKhoa = sv.MaKhoa
where Phai = N'Nam' and (TenKhoa = N'Anh Văn' or TenKhoa = N'Tin Học')
select * from DS3

--4
create view DS4
as
select HoSV,TenSV, YEAR(Getdate())-YEAR(NgaySinh) as Tuoi, TenKhoa from [dbo].DMKhoa k join [dbo].DSSinhVien sv on k.MaKhoa = sv.MaKhoa
where YEAR(Getdate())-YEAR(NgaySinh) between 20 and 25
select * from DS4

--5
create view DS5
as
select MaSV,Phai,MaKhoa, iif(HocBong > 500000, N'Học Bổng Cao', N'Mức trung bình') as MucHocBong from [dbo].DSSinhVien 
select * from DS5

--6
create view DS6
as
select * from [dbo].DSSinhVien
where HocBong =( select MAX(HocBong) from [dbo].DMKhoa k join [dbo].DSSinhVien sv on k.MaKhoa = sv.MaKhoa where TenKhoa = N'Anh Văn')
select * from DS6
--7
create view DS7
as
select sv.MaSV, HoSV, TenSV, Phai,NgaySinh,kq.MaMH,mh.TenMH,DiemCaoNhat
from ([dbo].DSSinhVien sv join [dbo].KetQua kq on kq.MaSV = sv.MaSV) 
	join (select MaMH,MAX(Diem) as DiemCaoNhat from [dbo].KetQua group by MaMH) a on a.MaMH = kq.MaMH
	join [dbo].DMMonHoc mh on mh.MaMH = kq.MaMH  
where Diem = DiemCaoNhat
select * from DS7 order by MaMH Desc
--8
create view DS8
as
select * from [dbo].DSSinhVien
where MaSV not in (select MaSV from [dbo].KetQua kq join [dbo].DMMonHoc mh on mh.MaMH = kq.MaMH
					where TenMH = N'Cơ Sở Dữ Liệu')
select * from DS8

/*create view a
as
select MaSV,MaMH,MAX(LanThi) as MaxLanThi from [dbo].KetQua
group by MaSV,MaMH
select * from a
create view b
as
select * from a where MaSV not in ( select MaSV from a where MaxLanThi = 2)
select *  from b
create view b
as
select * from a join [dbo].DSSinhVien sv on a.MaSV = sv.MaSV and a.
where */
--9 
create view DS9
as
select sv.MaSV,HoSV,TenSV,Phai,NgaySinh from [dbo].DSSinhVien sv join  (select MaSV,MaMH,MAX(LanThi) as MaxLanThi from [dbo].KetQua group by MaSV,MaMH) ds on ds.MaSV = sv.MaSV
where sv.MaSV not in (select MaSV from  (select MaSV,MaMH,MAX(LanThi) as MaxLanThi from [dbo].KetQua group by MaSV,MaMH) ds where ds.MaxLanThi = 2)
  
drop view DS9


exec sp_addlogin Login1,123
use QLSV
exec sp_adduser Login1, User1
grant select on [dbo].DSSinhVien to User1 with grant option

exec sp_addlogin Login2,123
use QLSV
exec sp_adduser Login2,User2
grant update on [dbo].DSSinhVien to User2 with grant option