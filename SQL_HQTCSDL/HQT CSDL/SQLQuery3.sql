Create procedure cau1 @masach nvarchar(10)
output
as
begin
declare @slg int
select @slg = sum(SLBan) from (tChiTietHDB join tHoaDonBan on tChiTietHDB.SoHDB = tHoaDonBan.SoHDB) join tSach on tSach.MaSach = tChiTietHDB.MaSach where @masach = tSach.MaSach and YEAR(NgayBan) = 2014
return @slg
end
declare @slgb int
exec cau1 'S01', @slgb output
print @slgb

create procedure cau4 @nam nvarchar(10)
output 
as
begin
declare @tiennhap int, @tienban int
select @tiennhap = sum(SLNhap * DonGiaBan) from (tChiTietHDN n join tHoaDonNhap hdn on n.SoHDN = hdn.SoHDN) join tSach s on s.MaSach = n.MaSach
where @nam = YEAR(NgayNhap)
return @tiennhap
end
declare @sltn int
exec cau4 '2018', @sltn output
print @sltn
drop procedure cau4
select * from proc_logs

