--1
create procedure cau12 @tinh nvarchar(50),/*@nvnam int output,*/@nvnu int output
as
begin
	select @nvnu = count(MaNV)
	from tNhanVien
	where @tinh = DiaChi and GioiTinh = 'Nam'

	/*select @nvnu = count(MaNV)
	from tNhanVien
	where @tinh = DiaChi and GioiTinh = 'Nữ'*/

end
declare @nvnu int/*, @nvnu int*/
exec cau12 @tinh = N'Hà Nội',@nvnu = @nvnu output/*,@nvnu = @nvnu output*/
print @nvnu
--print @nvnu
--print @nvnu
drop procedure cau12
--2

--3
exec sp_addlogin NguyenMaiTrang,123
use BT1CSDL
exec sp_adduser NguyenMaiTrang,NguyenMaiTrang
grant select,update on tSach to NguyenMaiTrang with grant option

exec sp_addlogin NguyenVanTrieu,123
use BT1CSDL
exec sp_adduser NguyenVanTrieu,NguyenVanTrieu
--grant select,update on tSach to NguyenMaiTrang with grant option