--1
create function cau1 (@nam int)
returns table
as 
	return (
		select MaNV,HO,TEN,PHAI,NTNS,NgayBD,MaPB,HINH,GHICHU from tNhanVien
		where @nam = YEAR(NTNS)
	)
	
select * from cau1('1963')
drop function cau1

--2
create function cau2 (@stn int)
returns table
as
	return(
		select MaNV,HO,TEN,PHAI,NTNS,NgayBD,MaPB,HINH,GHICHU, (YEAR(GETDATE())- YEAR(NgayBD)) as ThamNien from tNhanVien
		where @stn = (YEAR(GETDATE())- YEAR(NgayBD)) 
		)

select * from cau2('33')

--3
   
 CREATE FUNCTION Cau3_1(@ChucVu nvarchar(3)) 
RETURNS TABLE 
AS
RETURN (
	SELECT tNhanVien.MaNV, HO+ ' '+TEN as HovaTen,iif(Phai=1,N'Nu','Nam') as Phai,MaPB,ChucVu 
	FROM tNhanVien join tChiTietNhanVien ON tChiTietNhanVien.MaNV = tNhanVien.MaNV WHERE @ChucVu = ChucVu
)

SELECT * FROM Cau3_1('TL')

--4.
create function soNamLamViec(@maNV nvarchar(10))
returns int
begin
declare @soNam int
select @soNam = YEAR(getDate()) -Year(NgayBD) from tNhanVien where MaNV =
@maNV
return @soNam
end

create function danhSachNhanVienDuocTangLuongHomNay()
returns table
as
return
select * from tNhanVien where (Year(GETDATE()) - Year(NgayBD)) % 3 = 0

select *,dbo.soNamLamViec(MaNV) as ThamNien from danhSachNhanVienDuocTangLuongHomNay()

--5.
create function phuCap(@maNV nvarchar(10))
returns int
begin
declare @luongPhuCap int
select @luongPhuCap = case
when LEFT(MucDoCV,1) = 'A' then 10000000
when LEFT(MucDoCV,1) = 'B' then 8000000
when LEFT(MucDoCV,1) = 'C' then 5000000
end
from tChiTietNhanVien
where MaNV = @maNV
return @luongPhuCap
end

create function luong(@maNV nvarchar(10))
returns int
begin
declare @luong int
select @luong = 1490000*HSLuong+dbo.phuCap(MaNV)
from tChiTietNhanVien
where MaNV = @maNV
return @luong
end

create function TN(@maNV nvarchar(10))
returns int
begin
declare @TN int
declare @luong int = dbo.luong(@maNV)
select @TN = @luong-0.08*@luong-0.015*@luong-0.01*@luong-1100000-
iif(GTGC<>null,GTGC*4400000,0) from tChiTietNhanVien
where MaNV = @maNV
return @TN
end

create function thueTNCN(@maNV nvarchar(10))
returns int
begin
declare @thueTNCN int
declare @TN int = dbo.TN(@maNV)
select @thueTNCN = case
when @TN <=5000000 then @TN * 0.05
when @TN >5000000 and @TN <=10000000 then @TN * 0.1 - 0.25*1000000
when @TN >10000000 and @TN <=18000000 then @TN * 0.15 - 0.75*1000000
when @TN >18000000 and @TN <=32000000 then @TN * 0.2 - 1.65*1000000
when @TN >32000000 and @TN <=52000000 then @TN * 0.25 - 3.25*1000000
when @TN >52000000 and @TN <=80000000 then @TN * 0.3 - 5.85*1000000
when @TN >80000000 then @TN * 0.35 - 9.85*1000000
end
from tChiTietNhanVien
where MaNV = @maNV
return @thueTNCN
end

create function thucLinh(@maNV nvarchar(10))
returns int
begin
declare @thucLinh int
select @thucLinh = dbo.luong(@maNV)- (0.08* dbo.luong(@maNV)+ 0.015*
dbo.luong(@maNV) +0.01* dbo.luong(@maNV) + dbo.thueTNCN(@maNV)) from tNhanVien
where MaNV = @maNV
return @thucLinh
end

create function bangLuongNhanVien()
returns table
as
return
select
 tNhanVien.MaNV,
 Ho+' '+Ten as HoVaTen,
 iif(Phai=1,N'Nữ',N'Nam') as GioiTinh,
 ChucVu,
 tPhongBan.MaPB as MaPhongBan,
 dbo.luong(tNhanVien.MaNV) as Luong,
 0.08* dbo.luong(tNhanVien.MaNV) as BHXH,
 0.015* dbo.luong(tNhanVien.MaNV) as BHYT,
 0.01* dbo.luong(tNhanVien.MaNV) as BHTN,
 dbo.thueTNCN(tNhanVien.MaNV) as ThueTNCN,
 dbo.phuCap(tNhanVien.MaNV) as PhuCap,
 dbo.thucLinh(tNhanVien.MaNV) as ThucLinh
from (tNhanVien join tChiTietNhanVien on tNhanVien.MaNV = tChiTietNhanVien.MaNV)
join tPhongBan on tNhanVien.MaPB = tPhongBan.MaPB

select * from bangLuongNhanVien() order by MaPhongBan,HoVaTen

--6
CREATE PROCEDURE Cau6 @MaPhong nvarchar(2) out
AS
BEGIN
	DECLARE @SoNV int, @TenTruongPhong nvarchar(50)
	SELECT @SoNV = COUNT(MaNV)
	FROM ( SELECT MaNV FROM tNhanVien join tPhongBan ON tNhanVien.MaPB = tPhongBan.MaPB 
	WHERE @MaPhong = tPhongBan.MaPB ) as temp
	select @TenTruongPHong =  HO+' ' + TEN FROM tNhanVien join tPhongBan ON tNhanVien.MaPB = tPhongBan.MaPB 
	WHERE MaNV=TruongPhong
	PRINT @SoNV
	PRINT @TenTruongPhong
END

DECLARE @snv int, @ttp nvarchar(50)
exec @snv = Cau6 'KH'

--7.
create procedure SoTienLuongCuaPhong @maPhong nvarchar(5),@thang int,@nam int
as
begin
select MaPB,sum(dbo.luong(MaNV)) as TongTienLuongCuaPhong from tNhanVien where
MaPB=@maPhong and MONTH(NgayBD)>@thang and YEAR(NgayBD) >= @nam
group by MaPB
end

declare @maPhong nvarchar(5)
exec @maPhong = SoTienLuongCuaPhong 'KT',4,1990
print @maPhong
--exec SoTienLuongCuaPhong 'KT' ,4 ,1900
--print SoTienLuongCuaPhong