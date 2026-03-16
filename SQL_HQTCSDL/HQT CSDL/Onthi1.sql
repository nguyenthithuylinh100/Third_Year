--View
--1
alter view cau1 as
	select s.MaSach,TenSach from tSach s join tNhaXuatBan nxb on s.MaNXB = nxb.MaNXB
						join tChiTietHDN ctn on ctn.MaSach = s.MaSach
						join tHoaDonNhap hdn on hdn.SoHDN = ctn.SoHDN
			where nxb.TenNXB = N'NXB Giáo D?c' and YEAR(hdn.NgayNhap) = N'2014'
select * from cau1

select MaSach from tSach join tNhaXuatBan on tSach.MaNXB = tNhaXuatBan.MaNXB
where TenNXB = N'NXB Giáo D?c'
select s.MaSach,TenSach from tSach s
						join tChiTietHDN ctn on ctn.MaSach = s.MaSach
						join tHoaDonNhap hdn on hdn.SoHDN = ctn.SoHDN
			where  YEAR(hdn.NgayNhap) = N'2014'
--2
select * from tSach s join tChiTietHDB ctb on s.MaSach = ctb.MaSach
			join tHoaDonBan hdb on hdb.SoHDB = ctb.SoHDB
where s.MaSach not in (select MaSach from tChiTietHDB ctb join tHoaDonBan hdb on ctb.SoHDB = hdb.SoHDB
						where YEAR(NgayBan) = '2014')