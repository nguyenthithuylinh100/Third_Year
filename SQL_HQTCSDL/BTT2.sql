--bài 1
--1
CREATE FUNCTION fn_TimChuyenXeTheoLoTrinh(@maLoTrinh VARCHAR(20), @tenLoTrinh NVARCHAR(100))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        SoXe,
        MaTrongTai,
        SoLuongVT,
        NgayDi,
        NgayDen
    FROM ChiTietVanTai c join LoTrinh l on c.MaLoTrinh=l.MaLoTrinh
    WHERE l.MaLoTrinh = @maLoTrinh and l.TenLoTrinh=@tenLoTrinh
);
GO
SELECT * FROM fn_TimChuyenXeTheoLoTrinh('DN',N'Đà nẵng');

--2

CREATE FUNCTION fn_TTLoTrinh(@soXe NVARCHAR(100))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        l.MaLoTrinh,
		TenLoTrinh,
		DonGia,
		ThoiGianQD
    FROM LoTrinh l join ChiTietVanTai c on c.MaLoTrinh=l.MaLoTrinh
    WHERE c.SoXe = @soXe
);
GO
SELECT * FROM fn_TTLoTrinh(N'111');

--3
CREATE FUNCTION fn_HonTrongTai(@trongTai int)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        SoXe
    FROM ChiTietVanTai c join TrongTai t on c.MaTrongTai= t.MaTrongTai
    WHERE t.TrongTaiQD >= @trongTai
);
GO
SELECT * FROM fn_HonTrongTai(10);

--4
CREATE FUNCTION fn_HonTrongTaiDaCo(@trongTai int, @maLoTrinh NVARCHAR(100))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        count(SoXe) as N'Số xe có trọng tải QĐ >='
    FROM ChiTietVanTai c join TrongTai t on c.MaTrongTai= t.MaTrongTai
						join LoTrinh l on c.MaLoTrinh= l.MaLoTrinh
    WHERE t.TrongTaiQD >= @trongTai and l.MaLoTrinh=@maLoTrinh
);
GO
SELECT * FROM fn_HonTrongTaiDaCo(3, N'DN');

--5
CREATE PROCEDURE sp_DemSoXeTheoLoTrinh
    @MaLoTrinh NVARCHAR(20),      -- Đầu vào
    @SoLuongXe INT OUTPUT         -- Đầu ra
AS
BEGIN
    SELECT @SoLuongXe = COUNT(DISTINCT SoXe)
    FROM ChiTietVanTai
    WHERE MaLoTrinh = @MaLoTrinh;
END
GO

DECLARE @kq INT;
EXEC sp_DemSoXeTheoLoTrinh 
    @MaLoTrinh = N'DN', 
    @SoLuongXe = @kq OUTPUT;

PRINT N'Số lượng xe: ' + CAST(@kq AS NVARCHAR);

--6
create PROCEDURE sp_SoTienTheoMaLTvaNam
    @MaLoTrinh NVARCHAR(20), @namVT int,      -- Đầu vào
    @SoTien INT OUTPUT         -- Đầu ra
AS
BEGIN
    SELECT @SoTien = SUM(DonGia)
    FROM LoTrinh l join ChiTietVanTai c on l.MaLoTrinh=c.MaLoTrinh
    WHERE l.MaLoTrinh = @MaLoTrinh and year(c.NgayDi)=@namVT
END
GO

DECLARE @kq INT;
EXEC sp_SoTienTheoMaLTvaNam 
    @MaLoTrinh = N'HN', 
	@namVT= 2014,
    @SoTien = @kq OUTPUT;

PRINT N'Số tiền theo mã lộ trình và năm vận tải: ' + CAST(@kq AS NVARCHAR);

--7
create or alter PROCEDURE sp_SoTienTheoSoXevaNam
    @SoXe NVARCHAR(20), @namVT int,      -- Đầu vào
    @SoTien INT OUTPUT         -- Đầu ra
AS
BEGIN
    SELECT @SoTien = SUM(DonGia)
    FROM ChiTietVanTai c join LoTrinh l on l.MaLoTrinh=c.MaLoTrinh
    WHERE c.SoXe = @SoXe and year(c.NgayDi)=@namVT
END
GO

DECLARE @kq INT;
EXEC sp_SoTienTheoSoXevaNam 
    @SoXe = N'111', 
	@namVT= 2014,
    @SoTien = @kq OUTPUT;

PRINT N'Số tiền theo số xe và năm vận tải: ' + CAST(@kq AS NVARCHAR);

--8
create PROCEDURE sp_TrongTaiVuotQua
	@maTrongTai NVARCHAR(20), @SLXe int output
as
begin
	select @SLXe=count(SoXe)
	from ChiTietVanTai c join TrongTai t on c.MaTrongTai= t.MaTrongTai
	where t.TrongTaiQD>(select TrongTaiQD from TrongTai where MaTrongTai=@maTrongTai)
end
go

declare @kq int;
exec sp_TrongTaiVuotQua
	@maTrongTai= N'50', 
	@SLXe= @kq output;
print N'Số lượng xe vượt quá trọng tải quy định của mã trong tải trên là: '+ cast(@kq as nvarchar);

--bài 2
--1
CREATE FUNCTION fn_DSNhanVien(@Nam int)
RETURNS TABLE
AS
RETURN
(
    SELECT *
    FROM tNhanVien
    WHERE year(NTNS)=@Nam
);
GO
SELECT * FROM fn_DSNhanVien(1965);

--2
CREATE FUNCTION fn_DSNhanVienThamNien(@soNam int)
RETURNS TABLE
AS
RETURN
(
    SELECT MaNV,ho,ten,phai,ntns,NgayBD,year(getdate()) - year(NgayBD) as N'Số năm làm việc'
    FROM tNhanVien
    WHERE year(getdate()) - year(NgayBD)=@soNam
);
GO
SELECT * FROM fn_DSNhanVienThamNien(36);

--3
CREATE FUNCTION fn_NhanVienChucVu(@chucVu nvarchar(255))
RETURNS TABLE
AS
RETURN
(
    SELECT n.MaNV,ho,ten,phai,ntns,c.ChucVu
    FROM tNhanVien n join tChiTietNhanVien c on n.MaNV= c.MaNV
    WHERE c.ChucVu=@chucVu
);
GO
SELECT * FROM fn_NhanVienChucVu(N'TK');

--4
create or alter function fn_TangLuong()
returns table
as
return (
	select * from tNhanVien
	where day(getdate())=day(NgayBD)and month(getdate())=month(NgayBD) and (year(getdate()) - year(NgayBD))%3=0
);
go
select * from fn_TangLuong()
INSERT INTO tNhanVien
    (MaNV, HO, TEN, PHAI, NTNS, NgayBD, MaPB, HINH, GHICHU)
VALUES
    (N'061', N'Nguyễn', N'An', N'0', '2000-05-15', '2022-09-20', N'KT', null, N'Nhân viên mới');

--5
CREATE OR ALTER FUNCTION fn_BangLuong()
RETURNS TABLE
AS
RETURN
(
    WITH TinhLuong AS
    (
        SELECT 
            n.MaNV,
            HO,
            TEN,
			maPB,
            HSLuong,
            MucDoCV,
			GTGC,

            -- Phụ cấp theo mức độ công việc
            CASE 
                WHEN MucDoCV = 'A' THEN 10000000
                WHEN MucDoCV = 'B' THEN 8000000
                WHEN MucDoCV = 'C' THEN 5000000
                ELSE 0
            END AS PhuCap
        FROM tNhanVien n join tChiTietNhanVien c on n.MaNV=c.MaNV
    ),
    LuongTinh AS
    (
        SELECT *,
            (1490000 * HSLuong + PhuCap) AS LuongCoBan
        FROM TinhLuong
    ),
    BaoHiem AS
    (
        SELECT *,
            LuongCoBan * 0.08 AS BHXH,
            LuongCoBan * 0.015 AS BHYT,
            LuongCoBan * 0.01 AS BHTN
        FROM LuongTinh
    ),
    ThueTinh AS
    (
        SELECT *,
            (LuongCoBan - (LuongCoBan*0.08 + LuongCoBan*0.015 + LuongCoBan*0.01)
             - 11000000 - (GTGC * 4400000)) AS ThuNhapChiuThue
        FROM BaoHiem
    ),
    ThueFinal AS
    (
        SELECT *,
            CASE 
                WHEN ThuNhapChiuThue <= 0 THEN 0
                WHEN ThuNhapChiuThue <= 5000000 THEN ThuNhapChiuThue*0.05
                WHEN ThuNhapChiuThue <= 10000000 THEN ThuNhapChiuThue*0.1 - 250000
                WHEN ThuNhapChiuThue <= 18000000 THEN ThuNhapChiuThue*0.15 - 750000
                WHEN ThuNhapChiuThue <= 32000000 THEN ThuNhapChiuThue*0.2 - 1650000
                WHEN ThuNhapChiuThue <= 52000000 THEN ThuNhapChiuThue*0.25 - 3250000
                WHEN ThuNhapChiuThue <= 80000000 THEN ThuNhapChiuThue*0.3 - 5850000
                ELSE ThuNhapChiuThue*0.35 - 9850000
            END AS ThueTNCN
        FROM ThueTinh
    )
    SELECT 
        MaNV, HO, TEN,maPB,
        HSLuong, MucDoCV,
        LuongCoBan,
        PhuCap,
        BHXH, BHYT, BHTN,
        ThuNhapChiuThue,
        ThueTNCN,
        (LuongCoBan - (BHXH + BHYT + BHTN + ThueTNCN)) AS ThucLinh,
		CAST(GETDATE() AS DATE) AS NgayTao
		
    FROM ThueFinal
);
GO
SELECT * FROM dbo.fn_BangLuong();


--6
create or alter PROCEDURE sp_SoNVvaTruongP
    @maPB NVARCHAR(20),     -- Đầu vào
    @SoNV INT output, @truongPhong NVARCHAR(255) OUTPUT         -- Đầu ra
AS
BEGIN
    SELECT @SoNV=count(MaNV), @truongPhong=p.TruongPhong
	from tNhanVien n join tPhongBan p on n.MaPB=p.MaPB
	where p.MaPB= @maPB
	group by p.TruongPhong
END
GO

DECLARE @kq INT, @tenTP nvarchar(255);
EXEC sp_SoNVvaTruongP 
	@maPB=N'VP',
	@soNV=@kq output,
	@truongPhong=@tenTP output

PRINT N'số nhân viên của phòng đó là ' + CAST(@kq AS NVARCHAR)+' ' + N'và tên trưởng phòng là: ' +@tenTP ;

--7
CREATE OR ALTER PROCEDURE sp_TienLuongPB
    @maPB NVARCHAR(10),
    @ngay INT,
    @thang INT,
    @nam INT,
    @tienLuongPB INT OUTPUT
AS
BEGIN
    SET @tienLuongPB = 0;
    SELECT @tienLuongPB = SUM(ISNULL(fn.ThucLinh, 0))
    FROM tNhanVien n
    JOIN fn_BangLuong() fn ON n.MaNV = fn.MaNV
    WHERE n.MaPB = @maPB
      AND DAY(fn.NgayTao) = @ngay
      AND MONTH(fn.NgayTao) = @thang
      AND YEAR(fn.NgayTao) = @nam;
END
GO

DECLARE @kq INT;
EXEC sp_TienLuongPB
    @maPB = 'VP',
    @ngay = 20,
    @thang = 9,
    @nam = 2025,
    @tienLuongPB = @kq OUTPUT;

PRINT N'Tổng tiền lương của phòng ban trên là: ' + CAST(@kq AS NVARCHAR);
