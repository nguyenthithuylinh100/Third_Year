alter table tKhachHang
add SoLuongHD int default 0;
create or alter trigger trg_SLHoaDon on tHoaDonBan
for insert, update, delete
as begin
	update tKhachHang
	set SoLuongHD= SoLuongHD + s1.total
	from (select MaKH, count(*) as total from inserted group by MaKH) as s1 where tKhachHang.MaKH =s1.maKH

	update tKhachHang
	set SoLuongHD= SoLuongHD - s2.total
	from (select MaKH, count(*) as total from deleted group by MaKH) as s2 where tKhachHang.MaKH =s2.maKH
end

select * from tKhachHang

