--1
Create view DSSV
As
Select MaSV, HoSV, TenSV, HocBong from DSSinhVien

Select * from DSSV

--2
create view LK 
as
select HoSV+' '+TenSV as HotenSV, MaKhoa, NoiSinh, HocBong
from DSSinhVien
where HocBong>150000 and NoiSinh=N'Hà Nội'

select * from LK

--3
create view LKSV
as 
select MaSV, HoSV+' '+TenSV as HotenSV, k.tenKhoa, Phai
from DSSinhVien ds inner join DMKhoa k on ds.MaKhoa= k.MaKhoa
where Phai='Nam' and k.TenKhoa=N'Tin Học'

select * from LKSV

--4
create view SVtuoi
as 
select HoSV+' '+TenSV as HotenSV, YEAR(GETDATE()) - YEAR(NgaySinh) as Tuoi
from DSSinhVien
where 2025- YEAR(NgaySinh)>=20 and 2025- YEAR(NgaySinh) <=25

select * from SVtuoi

--5
create view ttHocBong
as 
select maSV, phai, MaKhoa, case when HocBong>500000 then N'Học bổng cao' else N'Mức trung bình' end as MucHB 
from DSSinhVien 

select * from ttHocBong

--6
create view hbCao
as 
select MaSV, HoSV+' '+TenSV as HotenSV, HocBong
from DSSinhVien
where HocBong > (select MAX(HocBong)
    from DSSinhVien d join DMKhoa k on d.MaKhoa=k.MaKhoa
    where TenKhoa = N'anh văn'
);
select * from hbCao

--7
create view diemCao
as 
select sv.MaSV, HoSV+' '+TenSV as HotenSV, k.Diem
from KetQua k join DSSinhVien sv on k.MaSV= sv.MaSV
where k.diem = (select MAX(diem) 
    from KetQua k 
	where MaMH=k.MaMH
);
select * from diemCao

--8
create view chuaThiCSDL
as select MaSV, HoSV+' '+TenSV as HotenSV
from DSSinhVien sv 
where not exists(
	select 1 from ketqua kq
	where kq.maSV=sv.maSV 
	and kq.maMH= 'CSDL'
);
select * from chuaThiCSDL

--9
create view SVkhongTruot
as select MaSV, HoSV+' '+TenSV as HotenSV
from DSSinhVien sv
where not exists(
	select 1 from ketqua kq
	where kq.maSV=sv.maSV 
	and kq.Diem<4
);
select * from SVkhongTruot

--bài 2
--1
create view DSHS10A1 
as select maHS, Ho+' '+TEN as Hoten, 
	case when NU=1 then N'Nữ' else 'Nam' end as GioiTinh
from DSHS
select * from DSHS10A1

--2
create login TranThanhPhong
with password='123';
use BT1_TKCSDL --quan ly hoc sinh
create user TranThanhPhong for login TranThanhPhong;
-- Phân quyền SELECT trên view DSHS10A1 cho user này
grant select on DSHS10A1 to TranThanhPhong;

create view DSHS10A2
as select maHS, Ho+' '+TEN as Hoten, 
	case when NU=1 then N'Nữ' else 'Nam' end as GioiTinh
from DSHS

create login PhamVanNhat
with password='123';
use BT1_TKCSDL --quan ly hoc sinh
create user PhamVanNhat for login PhamVanNhat;
-- Phân quyền SELECT trên view DSHS10A2 cho user này
grant select on DSHS10A2 to PhamVanNhat;

--3
CREATE VIEW V_BaoCao_KetThucNam
AS
SELECT TOP 1000
    hs.MaHS,
    hs.HO+' '+hs.ten as HoTen,
    NgaySinh,
    case when nu=1 then N'Nữ' else 'Nam' end as Gioitinh,
    Toan,
    Ly,
    Hoa,
    Van,
    CAST(((Toan + Van) * 2.0 + Ly + Hoa) / 6.0 AS DECIMAL(4,2)) AS DiemTB,
    CASE 
        WHEN ((Toan + Van) * 2.0 + Ly + Hoa) / 6.0 > 5
             AND 
             LEAST(Toan,Van,Ly,Hoa) > 4
        THEN N'Lên lớp'
        ELSE N'Lưu ban'
    END AS XepLoai
FROM DIEM d join DSHS hs on d.MAHS= hs.MAHS
ORDER BY XepLoai;

select * from  V_BaoCao_KetThucNam

--4 
CREATE VIEW HS_XuatSac 
AS
select
	hs.MALOP,
    hs.MaHS,
    hs.HO+' '+hs.ten as HoTen,
    Year(NgaySinh) as N'Năm sinh',
    case when nu=1 then N'Nữ' else 'Nam' end as Gioitinh,
    Toan,
    Ly,
    Hoa,
    Van,
    CAST(((Toan + Van) * 2.0 + Ly + Hoa) / 6.0 AS DECIMAL(4,2)) AS DiemTB,
    LEAST(Toan,Van,Ly,Hoa) AS DTN
FROM DIEM d join DSHS hs on d.MAHS= hs.MAHS
where ((Toan + Van) * 2.0 + Ly + Hoa) / 6.0>= 8.5 and 
	LEAST(Toan,Van,Ly,Hoa) >=8

select * from  HS_XuatSac

--5
CREATE VIEW HS_ThuKhoa
AS
select top 1 with ties
	hs.MALOP,
    hs.MaHS,
    hs.HO+' '+hs.ten as HoTen,
    Year(NgaySinh) as N'Năm sinh',
    case when nu=1 then N'Nữ' else 'Nam' end as Gioitinh,
    Toan,
    Ly,
    Hoa,
    Van,
    CAST(((Toan + Van) * 2.0 + Ly + Hoa) / 6.0 AS DECIMAL(4,2)) AS DiemTB,
    LEAST(Toan,Van,Ly,Hoa) AS DTN
FROM DIEM d join DSHS hs on d.MAHS= hs.MAHS
order by DiemTB desc

select * from  HS_ThuKhoa

--Bài 3
--1
create login Login1
with password ='123';
use BT1CSDL
create user User1 for login Login1
grant select on DSSinhVien to User1

create login Login2
with password ='123';
use BT1CSDL
create user User2 for login Login2
grant select,update on DSSinhVien to User2 with grant option;

--Đăng nhập SQL bằng Login1
use BT1CSDL
select *from DSSinhVien --được
update DSSinhVien set TenSV='Linh' where MaSV='A02' --không được

--Đăng nhập SQL bằng Login2
use BT1CSDL
select *from DSSinhVien --được
update DSSinhVien set TenSV='Linh' where MaSV='A01' --được
grant update on DSSinhVien to User1; --được và dòng update của User1 đã hoạt động



