CREATE DATABASE CSDL_QLKhachSan;
GO
USE CSDL_QLKhachSan;
GO

-- Bảng KHÁCH HÀNG
CREATE TABLE KHACHHANG (
    MaKH CHAR(10) PRIMARY KEY,
    HoTenKH NVARCHAR(50),
    DiaChi NVARCHAR(100),
    DienThoai CHAR(10),
    CCCD CHAR(12),
    GioiTinh NVARCHAR(5),
    NgaySinh DATE
);

-- Bảng NHÂN VIÊN
CREATE TABLE NHANVIEN (
    MaNV CHAR(10) PRIMARY KEY,
    HoTenNV NVARCHAR(50),
    SoCCCD CHAR(12),
    GioiTinh NVARCHAR(5),
    NgaySinh DATE,
    ChucVu NVARCHAR(30)
);

-- Bảng LOẠI PHÒNG
CREATE TABLE LOAIPHONG (
    MaLP CHAR(10) PRIMARY KEY,
    TenLoai NVARCHAR(30),
    DienTich FLOAT,
    DonGia FLOAT
);

-- Bảng PHÒNG
CREATE TABLE PHONG (
    MaPhong CHAR(10) PRIMARY KEY,
    MaLP CHAR(10),
    TinhTrang NVARCHAR(30),
    FOREIGN KEY (MaLP) REFERENCES LOAIPHONG(MaLP)
);

-- Bảng PHIẾU ĐẶT
CREATE TABLE PHIEUDAT (
    MaDatPhong CHAR(10) PRIMARY KEY,
    TenDatPhong NVARCHAR(50),
    NgayDuKienDen DATE,
    NgayDuKienDi DATE,
    PhuongThucDat NVARCHAR(30),
    MaKH CHAR(10),
    FOREIGN KEY (MaKH) REFERENCES KHACHHANG(MaKH)
);

-- Bảng CHI TIẾT PHÒNG ĐẶT
CREATE TABLE CHITIETPHONGDAT (
    MaDatPhong CHAR(10),
    MaLP CHAR(10),
    SLPhong INT,
    PRIMARY KEY (MaDatPhong, MaLP),
    FOREIGN KEY (MaDatPhong) REFERENCES PHIEUDAT(MaDatPhong),
    FOREIGN KEY (MaLP) REFERENCES LOAIPHONG(MaLP)
);

-- Bảng PHIẾU THUÊ
CREATE TABLE PHIEUTHUE (
    MaPT CHAR(10) PRIMARY KEY,
    MaDatPhong CHAR(10),
    NgayLapPhieu DATE,
    TienDatCoc FLOAT,
    KhuyenMai FLOAT,
    MaPhong CHAR(10),
    FOREIGN KEY (MaDatPhong) REFERENCES PHIEUDAT(MaDatPhong),
    FOREIGN KEY (MaPhong) REFERENCES PHONG(MaPhong)
);

-- Bảng HÓA ĐƠN THANH TOÁN
CREATE TABLE HOADONTT (
    MaHD CHAR(10) PRIMARY KEY,
    MaDatPhong CHAR(10),
    NgayTT DATE,
    NgayLapHD DATE,
    PhuongThucTT NVARCHAR(30),
    MaNV CHAR(10),
    GhiChu NVARCHAR(100),
    FOREIGN KEY (MaDatPhong) REFERENCES PHIEUDAT(MaDatPhong),
    FOREIGN KEY (MaNV) REFERENCES NHANVIEN(MaNV)
);
GO
-- BẮT ĐẦU CHÈN DỮ LIỆU
USE CSDL_QLKhachSan;
GO

-- 1. Bảng KHÁCH HÀNG
INSERT INTO KHACHHANG (MaKH, HoTenKH, DiaChi, DienThoai, CCCD, GioiTinh, NgaySinh) VALUES
('KH01', N'Nguyễn Văn An', N'Hà Nội', '0912345678', '012345678901', N'Nam', '1998-03-15'),
('KH02', N'Trần Thị Bình', N'Đà Nẵng', '0987654321', '098765432112', N'Nữ', '2000-07-12'),
('KH03', N'Lê Văn Cường', N'Hồ Chí Minh', '0909988776', '076543219876', N'Nam', '1995-11-01');

-- 2. Bảng NHÂN VIÊN
INSERT INTO NHANVIEN (MaNV, HoTenNV, SoCCCD, GioiTinh, NgaySinh, ChucVu) VALUES
('NV01', N'Phạm Minh Quân', '012312312312', N'Nam', '1990-01-10', N'Lễ tân'),
('NV02', N'Hoàng Thị Hồng', '034534534534', N'Nữ', '1994-09-22', N'Kế toán'),
('NV03', N'Nguyễn Đức Huy', '056756756756', N'Nam', '1988-04-05', N'Quản lý');

-- 3. Bảng LOẠI PHÒNG
INSERT INTO LOAIPHONG (MaLP, TenLoai, DienTich, DonGia) VALUES
('LP01', N'Thường', 25, 500000),
('LP02', N'Cao cấp', 35, 800000),
('LP03', N'Suite', 50, 1200000);

-- 4. Bảng PHÒNG
INSERT INTO PHONG (MaPhong, MaLP, TinhTrang) VALUES
('P101', 'LP01', N'Trống'),
('P102', 'LP01', N'Đã đặt'),
('P201', 'LP02', N'Trống'),
('P202', 'LP02', N'Đang thuê'),
('P301', 'LP03', N'Trống');

-- 5. Bảng PHIẾU ĐẶT
INSERT INTO PHIEUDAT (MaDatPhong, TenDatPhong, NgayDuKienDen, NgayDuKienDi, PhuongThucDat, MaKH) VALUES
('PD01', N'Đặt phòng thường 1', '2025-10-25', '2025-10-28', N'Trực tiếp', 'KH01'),
('PD02', N'Đặt phòng cao cấp', '2025-10-26', '2025-10-30', N'Online', 'KH02'),
('PD03', N'Đặt phòng suite', '2025-11-01', '2025-11-03', N'Trực tiếp', 'KH03');

-- 6. Bảng CHI TIẾT PHÒNG ĐẶT
INSERT INTO CHITIETPHONGDAT (MaDatPhong, MaLP, SLPhong) VALUES
('PD01', 'LP01', 1),
('PD02', 'LP02', 2),
('PD03', 'LP03', 1);

-- 7. Bảng PHIẾU THUÊ
INSERT INTO PHIEUTHUE (MaPT, MaDatPhong, NgayLapPhieu, TienDatCoc, KhuyenMai, MaPhong) VALUES
('PT01', 'PD01', '2025-10-25', 200000, 0, 'P101'),
('PT02', 'PD02', '2025-10-26', 300000, 100000, 'P201');

-- 8. Bảng HÓA ĐƠN THANH TOÁN
INSERT INTO HOADONTT (MaHD, MaDatPhong, NgayTT, NgayLapHD, PhuongThucTT, MaNV, GhiChu) VALUES
('HD01', 'PD01', '2025-10-28', '2025-10-28', N'Tiền mặt', 'NV02', N'Khách thanh toán đủ'),
('HD02', 'PD02', '2025-10-30', '2025-10-30', N'Chuyển khoản', 'NV02', N'Đã giảm 100k khuyến mãi');

