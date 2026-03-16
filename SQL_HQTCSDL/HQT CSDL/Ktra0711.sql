--1
create view caumot as
select top 3 nv.MaNV, sum(SLBan * DonGiaBan) as DoanhThu from tNhanVien nv join tHoaDonBan hdb on nv.MaNV = hdb.MaNV
		join tChiTietHDB ctb on ctb.SoHDB = hdb.SoHDB
		join tSach s on ctb.MaSach = s.MaSach
group by nv.MaNV
order by DoanhThu DESC;
select * from caumot
--2
/*alter trigger cauhai 
on tChiTietHDB
after insert, update, delete as
begin
	update tKhachHang
	set SLS = (select sum(SLBan) from tChiTietHDB ctb where MaKH = tKhachHang.MaKH),
	TongTien = (SELECT SUM(ThanhTien) FROM tChiTietHDB ctb WHERE MaKH = tKhachHang.MaKH)
	from tChiTietHDB join tHoaDonBan hdb on tChiTietHDB.SoHDB = hdb.SOHDB
	join inserted on tChiTietHDB.SoHDB = inserted.SoHDB
	join deleted on deleted.SoHDB = tChiTietHDB.SoHDB
	--WHERE MaKH = NEW.MaKH;
end*/
--2
alter trigger cauhai on tChiTietHDB for insert, update, delete as
begin
	declare @makh nvarchar(10), @sohdb nvarchar(10), @soluongsach int, @tongtien int 
	select @sohdb=SoHDB from inserted
	select @makh=MaKH from tHoaDonBan
	select @soluongsach=sum(SLBan), @tongtien= sum(s.DonGiaBan*SLBan)
	from tHoaDonBan hdb join inserted ct on hdb.SoHDB=ct.SoHDB
						join tSach s on ct.MaSach = s.MaSach
	update tKhachHang
	set SLS =@soluongsach, TongTien=@tongtien
	where MaKH=@makh
end
select * from tChiTietHDB

select * from tKhachHang
update tChiTietHDB set SLBan=10 where MaSach=N'S01'
	
--3
create procedure cauba_1 @mancc nvarchar(10), @sln int output, @slb int output as
begin
	select @sln=sum(SLNhap)
	from tHoaDonNhap hdn join tChiTietHDN ct on hdn.SoHDN=ct.SoHDN
						join tSach s on ct.MaSach = s.MaSach
	where MaNCC=@mancc
	select @slb=sum(SLBan)
	from tHoaDonNhap hdn join tChiTietHDN ct on hdn.SoHDN=ct.SoHDN
						join tSach s on ct.MaSach = s.MaSach
						join tChiTietHDB cthdb on cthdb.MaSach=s.MaSach
	where MaNCC=@mancc
end
declare @b int, @n int
exec cauba_1 N'NCC01', @n output, @b output
print 'soluong ban la : ' + cast(@b as nvarchar(10))
print 'soluong nhap la : ' + cast(@n as nvarchar(10))



	/*select ncc.MaNCC, sum(SLBan) as Soluongban from tSach s join tChiTietHDB ctb on s.MaSach = ctb.MaSach
	join tHoaDonBan hdb on hdb.SoHDB = ctb.SoHDB
	where @mcc = ncc.MaNCC*/
/*create trigger cauhai_01 
on tChiTietHDB
after insert, update, delete as
begin
	update tKhachHang
	set SLS = (select sum(SLBan) from tHoaDonBan hdb where SoHDB = tChiTietHDB.SoHDB),
	TongTien = (SELECT SUM(ThanhTien) FROM tChiTietHDB ctb WHERE MaKH = tKhachHang.MaKH)
	from tChiTietHDB join tHoaDonBan hdb on tChiTietHDB.SoHDB = hdb.SOHDB
	join inserted on tChiTietHDB.SoHDB = inserted.SoHDB
	join deleted on deleted.SoHDB = tChiTietHDB.SoHDB
	--WHERE MaKH = NEW.MaKH;
end

/*

	alter table tKhachHang add SoLuongSach int
go
alter table tKhachHang add TongTien int
create trigger cau2 on tChiTietHDB for insert, update, delete as
begin
	declare @makh nvarchar(10), @sohdb nvarchar(10), @soluongsach int, @tongtien int 
	select @sohdb=SoHDB from inserted
	select @makh=MaKH from tHoaDonBan
	select @soluongsach=sum(SLBan), @tongtien= sum(s.DonGiaBan*SLBan)
	from tHoaDonBan hdb join tChiTietHDB ct on hdb.SoHDB=ct.SoHDB
						join tSach s on ct.MaSach = s.MaSach
	update tKhachHang
	set SoLuongSach =@soluongsach, TongTien=@tongtien
	where MaKH=@makh
end
select * from tChiTietHDB

select * from tKhachHang
update tChiTietHDB set SLBan=10 where MaSach=N'S01'
	
	SET so_luong_sach = (SELECT SUM(so_luong) FROM chi_tiet_ban WHERE ma_khach_hang = khach_hang.ma_khach_hang),
        tong_tien = (SELECT SUM(tong_tien) FROM chi_tiet_ban WHERE ma_khach_hang = khach_hang.ma_khach_hang)
    WHERE ma_khach_hang = NEW.ma_khach_hang;*/
--3
/*alter procedure cauba @mcc nvarchar(10), @sln int output,@slb int output
as
begin 
	select sum(SLNhap) as Soluongnhap  from tSach s join tChiTietHDN ctn on s.MaSach = ctn.MaSach
	join tHoaDonNhap hdn on hdn.SoHDN = ctn.SoHDN
	join tNhaCungCap ncc on ncc.MaNCC = hdn.MaNCC
	where @mcc = ncc.MaNCC
	--group by ncc.MaNCC, SUM(SLNhap)
	
	select sum(SLBan) as Soluongban  from tSach s join tChiTietHDB ctb on s.MaSach = ctb.MaSach
	join tHoaDonNhap hdn on hdn.SoHDN = ctb.SoHDB
	join tChiTietHDN ctn on hdn.SoHDN = hdn.SoHDN
	join tNhaCungCap ncc on ncc.MaNCC = hdn.MaNCC
	where @mcc = ncc.MaNCC

end*/