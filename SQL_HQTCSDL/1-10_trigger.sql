
--8. Thêm trường số lượng hóa đơn vào bảng khách hàng và cập nhật tự động cho trường này mỗi khi thêm, sửa, xóa hóa đơn

alter table select * from tKhachHang
add SoLuongHD int default 0;

update tKhachHang set SoLuongHD = 0 where SoLuongHD is null;

create or alter trigger trg_CapNhatSoLuongHD
on tHoaDonBan
after insert, update, delete
as
begin
	-- Tăng số lượng khi thêm mới
    update kh
    set SoLuongHD = SoLuongHD + s1.total
    from tKhachHang kh
    join (
        select MaKH, count(*) as total
        from inserted
        group by MaKH
    ) s1 on kh.MaKH = s1.MaKH;
    -- Giảm số lượng khi xóa
    update kh
    set SoLuongHD = SoLuongHD - s2.total
    from tKhachHang kh
    join (
        select MaKH, count(*) as total
        from deleted
        group by MaKH
    ) s2 on kh.MaKH = s2.MaKH;

    -- Trường hợp update 
    update kh
    set SoLuongHD = SoLuongHD - s3.total
    from tKhachHang kh
    join (
        select d.MaKH, count(*) as total
        from deleted d
        left join inserted i on d.SoHDB = i.SoHDB
        where d.MaKH <> i.MaKH
        group by d.MaKH
    ) s3 on kh.MaKH = s3.MaKH;

    update kh
    set SoLuongHD = SoLuongHD + s4.total
    from tKhachHang kh
    join (
        select i.MaKH, count(*) as total
        from inserted i
        left join deleted d on i.SoHDB = d.SoHDB
        where d.MaKH <> i.MaKH
        group by i.MaKH
    ) s4 on kh.MaKH = s4.MaKH;
end
-- KH01 mua 2 hóa đơn
insert into tHoaDonBan(SoHDB, MaNV, NgayBan, MaKH)
values 
('HDB16', 'NV01', '2025-10-01', 'KH01'),
('HDB15', 'NV01', '2025-10-02', 'KH01');

-- KH02 mua 1 hóa đơn
insert into tHoaDonBan(SoHDB, MaNV, NgayBan, MaKH)
values 
('HDB17', 'NV02', '2025-10-03', 'KH02');

delete thoadonban where sohdb='HDB16'
select * from thoadonban

9. Thêm trường số sản phẩm vào bảng hóa đơn bán, cập nhật tự động cho trường này mỗi khi
thêm, xóa, sửa chi tiết hóa đơn
10. Thêm trường tổng tiền cho hóa đơn bán, cập nhật tự động cho trường này mỗi khi thêm,
xóa, sửa chi tiết hóa đơn
11. Số lượng trong bảng Sách là số lượng tồn kho, cập nhật tự động dữ liệu cho trường này
mỗi khi nhập hay bán sách
12. Thêm trường Tổng tiền tiêu dùng cho bảng khách hàng, cập nhật thông tin cho trường
này.
13. Thêm trường Số đầu sách cho bảng nhà cung cấp, cập nhật tự động số đầu sách nhà cung
cấp cung cấp cho cửa hàng
14. Thêm trường Số lượng sách và Tổng tiền hàng vào bảng nhà cung cấp, cập nhật dữ liệu
cho trường này mỗi khi nhập hàng.
15.Tạo trigger trên bảng thoadonban thực hiện xóa các chi tiết hóa đơn mỗi khi xóa hóa đơn

select * from thoadonban 

alter table tHoaDonBan
add SoSanPham int default 0;

select * from tHoaDonBan

create or alter trigger trg_CapNhatSoSanPham
on  tChiTietHDB
after insert, update, delete
as
begin
    declare @SoHDB varchar(10), @TongSP int;

    -- Lấy SoHDB từ inserted, nếu không có thì lấy từ deleted
    select @SoHDB = SoHDB from inserted;
    if @SoHDB is null
        select @SoHDB = SoHDB from deleted;

    -- Tính tổng số lượng sản phẩm trong chi tiết hóa đơn
    select @TongSP = isnull(sum(SLBan),0)
    from tChiTietHDB
    where SoHDB = @SoHDB;

    -- Cập nhật lại vào bảng hóa đơn bán
    update tHoaDonBan
    set SoSanPham = @TongSP
    where SoHDB = @SoHDB;
end;


-- Thêm hóa đơn
insert into tHoaDonBan(SoHDB, MaNV, NgayBan, MaKH)
values ('HDB30', 'NV01', '2025-10-01', 'KH01');

-- Thêm chi tiết hóa đơn
insert into tChiTietHDB(SoHDB, MaSP, SoLuong, DonGia)
values ('HDB30', 'SP01', 4, 10000),
       ('HDB30', 'SP02', 2, 20000);

-- Kiểm tra
select SoHDB, SoSanPham from tHoaDonBan where SoHDB='HDB30';


--câu 8
CREATE TRIGGER trg_UpdateSLHDB
ON tHoaDonBan
AFTER INSERT, DELETE, UPDATE
AS
BEGIN
    UPDATE tHoaDonBan
    SET SLHoaDon = SLHoaDon + total
	FROM (SELECT MaKH ,COUNT(*) AS total FROM inserted GROUP BY MaKH) AS s1
	WHERE tHoaDonBan.MaKH = s1.MaKH
 
	UPDATE tHoaDonBan
    SET SLHoaDon = SLHoaDon - total
	FROM (SELECT MaKH ,COUNT(*) AS total FROM deleted GROUP BY MaKH) AS s1
	WHERE tHoaDonBan.MaKH = s1.MaKH
END;


--câu 9 Thêm trường tổng tiền cho hóa đơn bán, cập nhật tự động cho trường này mỗi khi thêm, xóa, sửa chi tiết hóa đơn

ALTER TABLE tHoaDonBan ADD TongTien FLOAT DEFAULT 0;
 
CREATE TRIGGER trg_UpdateTongTienHDB
ON tChiTietHDB
AFTER INSERT, DELETE, UPDATE
AS
BEGIN
    UPDATE tHoaDonBan
    SET TongTien = TongTien + total
	FROM (SELECT SoHDB ,SUM(ThanhTien * (1 - ISNULL(KhuyenMai,0)/100.0)) AS total FROM inserted GROUP BY SoHDB) AS s1
	WHERE tHoaDonBan.SoHDB = s1.SoHDB
 
	UPDATE tHoaDonBan
    SET TongTien = TongTien - total
	FROM (SELECT SoHDB ,SUM(ThanhTien * (1 - ISNULL(KhuyenMai,0)/100.0)) AS total FROM deleted GROUP BY SoHDB) AS s1
	WHERE tHoaDonBan.SoHDB = s1.SoHDB
END;


12. Thêm trường Tổng tiền tiêu dùng cho bảng khách hàng, cập nhật thông tin cho trường
này.
select * from tKhachHang
alter table tKhachHang
add tienTD int default 0
update tKhachHang set tienTD = 0 where tienTD is null;

select * from tHoaDonban

--câu 12 Thêm trường Số đầu sách cho bảng nhà cung cấp, cập nhật tự động số đầu sách nhà cung cấp cung cấp cho cửa hàng

create or alter trigger cau12 on tSach
after insert, update
as begin
	declare @masach nvarchar(10), @masach1 nvarchar(10), @masach2 nvarchar(10), @soHDN nvarchar(10), @maNCC nvarchar(10)
	select @masach1=masach from inserted
	select @masach2=masach from deleted
	set @masach=isnull(@masach1,@masach2)
	select top 1 @soHDN=sohdn from tChiTietHDN where MaSach=@masach
	select @maNCC= mancc from tHoaDonNhap where SoHDN=@soHDN
	if exists(select 1 from inserted)
		update tNhaCungCap set sodausach=sodausach+1 where MaNCC=@maNCC
	if exists(select 1 from deleted)
		update tNhaCungCap set sodausach=sodausach-1 where MaNCC=@maNCC
end