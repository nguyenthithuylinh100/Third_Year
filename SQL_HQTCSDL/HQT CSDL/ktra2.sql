--1
use QLKhachSan
go
create procedure cau1 @loaikh nvarchar(10), @songay int output
as
begin
	select SoNgayO from tChiTietKH ct join tDoanhThu dt on ct.MaDK = dt.MaDK
	where @loaikh = 
end
declare @ngaytp int, @thang int,@nam int
exec cau1 '1',@ngaytp = @ngaytp output,@thang = @thang output, @nam = @nam output
print @ngaytp
print @thang
print @nam
--2
create function cau2 (@lp nvarvhar(10))
returns table as
return(
	select p.SoPhong from tPhong p join tDangKy dk on p.SoPhong = dk.SoPhong
	where @lp = p.LoaiPhong and p.SoPhong not in(select SoPhong from dk )
 select * from cau2('A')
 --3
 create view cau03 
 as
	declare @ngay int,@thang int,@nam int 
	select TenKH,dk.MaDK,LoaiKH,NgaySinh,Phai,DiaChi,DienThoai,SoPhong,LoaiPhong,Ngay = @ngay,Thang = @thang,Nam = @nam  from tChiTietKH ct join tDangKy dk on ct.MaDK = dk.MaDK
	where Ngay between day(NgayVao) and day(NgayRa) and Thang between month(NgayVao) and month(NgayRa) and Nam between Year(NgayVao) and Year(NgayRa)
select * from cau03(26,04,1998)
--4
--5
--1
alter PROCEDURE tinh_so_ngay_thue_phong
AS
BEGIN
    SELECT SUM(DATEDIFF(day,NgayVao,NgayRa)) AS so_ngay_thue_phong
    FROM tDangKy join tChiTietKH on tDangKy.MaDK = tChiTietKH.MaDK
    group by LoaiKH
END;

--declare @songay int 
exec tinh_so_ngay_thue_phong ;
--print tinh_so_ngay_thue_phong
--drop procedure tinh_so_ngay_thue_phong
--2
CREATE FUNCTION get_empty_rooms_by_room_type(@room_type VARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT RoomNumber
    FROM Rooms
    WHERE RoomType = @room_type AND RoomNumber NOT IN (
        SELECT RoomNumber    
        FROM Reservations
        WHERE CheckInDate <= GETDATE() AND CheckOutDate >= GETDATE()
    )
)
