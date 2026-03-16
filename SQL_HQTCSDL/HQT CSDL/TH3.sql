/*
. Tạo TRIGGER
1. Kiểm soát giới tính của nhân viên chỉ được nhập giá trị là ‘Nam’ hoặc ‘Nữ’
2. Kiểm soát ngày vào làm (NgayLV) của nhân viên phải sau ngày sinh và đảm bảo 
nhân viên trên 18 tuổi
3. Thêm trường Đơn vị tính vào bảng Hàng hóa. Kiểm soát đơn vị tính khi nhập 
hàng hóa chỉ được chứa từ “Cái”, “Hộp”, “Thùng”, “Kg”, “Chiếc”
4. Tạo trigger cập nhật tự động giá của bảng hàng hóa sang bảng chi tiết hóa đơn 
mỗi khi thêm mới bản ghi
5. Thêm trường ChietKhau vào bảng CT_Hoadon và cập nhật tự động trường này 
bằng 15% giá bán
6. Thêm Trường ThanhTien và cập nhật tự động cho trường này
7. Cập nhật lại giá của bảng hàng hóa sang bảng chi tiết hóa đơn

Tạo FUNCTION
1. Tạo hàm lấy danh sách nhân viên theo quê quán
2. Tạo hàm lấy danh sách hóa đơn theo nhân viên và ngày (ngày/tháng/năm)
3. Tạo hàm tính tổng tiền của từng hóa đơn với mã hóa đơn là tham số đầu vào
4. Tạo hàm lấy danh sách nhà cung cấp theo mã hàng
5. Tạo hàm lấy danh sách các mặt hàng theo mã nhà cung cấp
6. Cho danh sách các khách hàng ở một quận nào đó
*/
--1
create trigger check_gt on NHANVIEN for insert, update as
	if exists (select * from inserted where [Gioi Tinh] not in ('Nam','Nữ'))
	begin
		raiserror ('Giới tính của nhân viên chỉ được nhập giá trị Nam hoặc Nữ', 16,1)
		rollback transaction
	end
--2
CREATE TRIGGER check_ngaylv ON NHANVIEN
FOR INSERT, UPDATE
AS
DECLARE @ngaysinh DATE, @ngaylv DATE
SELECT @ngaysinh = NgaySinh, @ngaylv = NgayLV FROM inserted
IF (@ngaylv <= @ngaysinh OR DATEDIFF(YEAR, @ngaysinh, @ngaylv) < 18)
BEGIN
    RAISERROR ('Ngày vào làm của nhân viên phải sau ngày sinh và đảm bảo nhân viên trên 18 tuổi', 16, 1)
    ROLLBACK TRANSACTION
END
--3
CREATE TRIGGER check_donvitinh ON HANGHOA
FOR INSERT, UPDATE
AS
IF EXISTS (SELECT * FROM inserted WHERE DonViTinh NOT IN ('Cái', 'Hộp', 'Thùng', 'Kg', 'Chiếc'))
BEGIN
    RAISERROR ('Đơn vị tính khi nhập hàng hóa chỉ được chứa từ Cái, Hộp, Thùng, Kg, Chiếc', 16, 1)
    ROLLBACK TRANSACTION
END

--4\
CREATE TRIGGER update_gia ON HANGHOA
FOR INSERT, UPDATE
AS
UPDATE CT_HOADON
SET GiaBan = inserted.GiaBan
FROM CT_HOADON
JOIN inserted ON CT_HOADON.MaHH = inserted.MaHH
/*--5
CREATE TRIGGER update_chietkhau ON CT_Hoadon
FOR INSERT, UPDATE
AS
UPDATE CT_Hoadon
SET ChietKhau = GiaBan * 0.15
FROM CT_Hoadon
JOIN inserted ON CT_Hoadon.MaHoaDon = inserted.MaHoaDon AND CT_Hoadon.MaHang = inserted.MaHang
*/
--5
CREATE TRIGGER update_chietkhau ON CT_HOADON
FOR INSERT, UPDATE
AS
UPDATE CT_HOADON
SET ChietKhau = CT_HOADON.GiaBan * 0.15
FROM CT_Hoadon
JOIN inserted ON CT_Hoadon.MaHD = inserted.MaHD AND CT_Hoadon.MaHH = inserted.MaHH
--6
CREATE TRIGGER capnhat
ON dbo.CT_HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE dbo.CT_HOADON
    SET ThanhTien = SL * GiaBan
END;
--7
CREATE TRIGGER capnhatgia
ON HANGHOA
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE CT_HOADON
    SET CT_HOADON.GiaBan = HANGHOA.GiaBan
    FROM CT_HOADON
    JOIN HANGHOA ON CT_HOADON.MaHH = HANGHOA.MaHH
END;

--Bai2
--1
create function cau01 (@qq nvarchar(50))
returns table as
	return (
		select MaNV,HoTen,QueQuan,[Gioi Tinh],SDT,NgaySinh,NgayLV from NHANVIEN
		where QueQuan like N'%' + @qq+'%'
		)
select * from cau01(N'Cầu Giấy')
--2
create function cau02 (@manv nvarchar(10),@ngay int,@thang int,@năm int)
returns table as
	return (
		select MaHD,MaKH,NHANVIEN.MaNV,NgayLap from NHANVIEN join HOADON on NHANVIEN.MaNV = HOADON.MaNV
		where @manv = NHANVIEN.MaNV and @ngay = DAY(NgayLap) and @thang = MONTH(NgayLap) and @năm = YEAR(NgayLap)
		)
	select * from cau02('0001',16,3,2015)
--3
create function cau03 (@mahd nvarchar(10)) 
returns table as
	return (
		select HOADON.MaHD, sum (SL * HANGHOA.GiaBan) as TT from (HANGHOA join CT_HOADON on HANGHOA.MaHH = CT_HOADON.MaHH) join HOADON on HOADON.MaHD = CT_HOADON.MaHD
		where  HOADON.MaHD = @mahd
		group by HOADON.MaHD
	)
select * from cau03('0010')
--cau4
create function cau04(@mahh nvarchar(10))
returns table as
	return