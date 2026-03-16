--1
create procedure cau111 @nam int, @SLN int output,@SLB int output as
begin
	select @SLN = SUM(SLNhap)
	from  tChiTietHDN ctn join tHoaDonNhap hdn on hdn.SoHDN = ctn.SoHDN
	where @nam = YEAR(NgayNhap)
	select @SLB = SUM(SLBan)
	from  tChiTietHDB ctb join tHoaDonBan hdb on hdn.SoHDB= ctn.SoHDB
	where @nam = YEAR(NgayBan)
end

declare @sln int,@slb int
exec cau111 2014,@sln output,@slb output
print @sln
print @slb

drop procedure cau111
--2
/*create trigger cau222
on tHoaDonBan
for insert, update, delete as
begin
	Update tHoaDonBan
	set TongTien = ISNULL
end*/
CREATE TRIGGER cau222 ON tHoaDonBan
AFTER INSERT, UPDATE, DELETE as
BEGIN
    UPDATE tHoaDonBan SET TongTien = (SELECT SUM(SLBan * DonGiaBan) FROM tChiTietHDB 
				join tHoaDonBan on tChiTietHDB.SoHDB = tHoaDonBan.SoHDB 
				join tSach on tChiTietHDB.MaSach = tSach.MaSach) 
END;

--3
create function cau333 (@mtl nvarchar(10))
returns table as
return (
	select TenSach,TenTheLoai, sum(SLBan) as slb,sum(SLNhap) as sln  from tTheLoai tl join tSach s on tl.MaTheLoai = s.MaTheLoai
			join tChiTietHDB ctb on ctb.MaSach = s.MaSach
			join tChiTietHDN ctn on ctn.MaSach = s.MaSach
	where tl.MaTheLoai = @mtl
	group by TenSach,TenTheLoai)
select * from cau333('TL01')
drop function cau333