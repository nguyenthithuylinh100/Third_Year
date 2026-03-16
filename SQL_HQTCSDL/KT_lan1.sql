
--2
CREATE OR ALTER PROCEDURE sp_Cau2
    @MaPhong NVARCHAR(10),
    @Nam INT,
    @DoanhThu INT OUTPUT
AS
BEGIN
    SELECT 
        @DoanhThu = ISNULL(SUM(DATEDIFF(DAY, PT.Thoigiancheckin, PT.Thoigiancheckout) * L.Dongiaphong), 0)
    FROM PHIEUTHUE PT
        JOIN PHONG P ON PT.MaPhong = P.MaPhong
        JOIN LOAIPHONG L ON P.MaLP = L.MaLP
    WHERE 
        YEAR(PT.Thoigiancheckout) = @Nam
        AND P.MaPhong = @MaPhong;
END;
GO

DECLARE @kq INT;
EXEC sp_Cau2
    @MaPhong = 'P101',
    @Nam = 2022,
    @DoanhThu = @kq OUTPUT;

PRINT N'Doanh thu thu được từ phòng P101 trong năm 2022 là: ' + CAST(@kq AS NVARCHAR(20));

SELECT @kq AS DoanhThu; -- để kiểm tra

select * from phong

--3
CREATE OR ALTER FUNCTION fn_Cau3(
    @maNV NVARCHAR(10),
    @thang INT,
    @nam INT
)
RETURNS TABLE
AS
RETURN
(
	SELECT 
		N.MaNV AS N'Mã nhân viên',
		N.TenNV AS N'Tên nhân viên',
		H.MaHDTT AS N'Mã hóa đơn thanh toán',
		H.NgayTT AS N'Ngày thanh toán',
		H.MaBooking AS N'Mã Booking',
		C.MaLP AS N'Mã loại phòng',
		SUM(C.SLPhong) AS N'Số lượng phòng'
	FROM NHANVIEN N 
		JOIN HOADONTT H ON N.MaNV = H.MaNV
		JOIN CHITIETPHONGDAT C ON C.MaBooking = H.MaBooking
	WHERE 
		N.MaNV = @maNV
		AND MONTH(H.NgayTT) = @thang
		AND YEAR(H.NgayTT) = @nam
	GROUP BY 
		N.MaNV, N.TenNV, H.MaHDTT, H.NgayTT, H.MaBooking, C.MaLP
);
SELECT * FROM fn_Cau3('NV001',12,2022)

--4 thêm trường số lượng hóa đơn vào bảng nhân viên tạo trigger cập nhật tự động 
--cho trường này mỗi khi thêm sửa xóa ở bảng hóa đơn thanh toán
ALTER TABLE NHANVIEN
ADD SoLuongHD INT DEFAULT 0;


update NHANVIEN
set SoLuongHD = isnull(s.soluong, 0)
from NHANVIEN n
left join (
    select MaNV, count(*) as soluong
    from HOADONTT 
    group by MaNV
) as s on n.MaNV = s.MaNV;

CREATE OR ALTER TRIGGER trg_Cau4
ON HOADONTT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    -- Giảm
    UPDATE N
    SET N.SoLuongHD = ISNULL(N.SoLuongHD, 0) - ISNULL(X.SoLuong, 0)
    FROM NHANVIEN N
    JOIN (
        SELECT MaNV, COUNT(*) AS SoLuong
        FROM deleted
        GROUP BY MaNV
    ) AS X ON N.MaNV = X.MaNV;

    -- Tăng 
    UPDATE N
    SET N.SoLuongHD = ISNULL(N.SoLuongHD, 0) + ISNULL(X.SoLuong, 0)
    FROM NHANVIEN N
    JOIN (
        SELECT MaNV, COUNT(*) AS SoLuong
        FROM inserted
        GROUP BY MaNV
    ) AS X ON N.MaNV = X.MaNV;
END;

UPDATE HOADONTT
SET MaNV = 'NV001'
WHERE MaHDTT = 'HDTT0001';

drop trigger trg_Cau4

select * from HOADONTT
select * from NHANVIEN
select * from PHIEUDAT




--5
CREATE OR ALTER VIEW v_Cau5
as
select k.MaKH, TenKH, h.MaBooking, NgayDenDukien, NgayDiDuKien, MaHDTT, NgayLapHD, NgayTT, PhuongthucTT
from KHACHHANG k join PHIEUDAT p on k.MaKH=p.MaKH
join HOADONTT h on h.MaBooking=p.MaBooking
where NgayDenDukien between '2022-12-12' and '2022-12-19'

select * from v_Cau5

--6


create login BuiNgocTien with password='123';

create user BuiNgocTien for login BuiNgocTien;

grant select, insert, update on LOAIPHONG to BuiNgocTien with grant option;

--check
USING QLKhachSan_NguyenThiThuyLinh_231230824
SELECT * FROM LOAIPHONG

UPDATE LOAIPHONG
SET Kieuphong='DELUXE SINGLE' WHERE MaLP='Deluxe01'

INSERT INTO LOAIPHONG VALUES('Superior04','Superior dual',50,999999999)

DELETE FROM LOAIPHONG WHERE MaLP='Deluxe01' --không được


create login TranVanDung with password='123'; 

create user TranVanDung for login TranVanDung;

--trong quyền truy cập của BuiNgocTien tạo query 
grant select, update on LOAIPHONG to TranVanDung;


--check
USE QLKhachSan_NguyenThiThuyLinh_231230824
SELECT * FROM LOAIPHONG

UPDATE LOAIPHONG
SET Kieuphong='deluxe single' WHERE MaLP='Deluxe01'

INSERT INTO LOAIPHONG VALUES('Superior05','Superior dual',50,999999999) -- không được

DELETE FROM LOAIPHONG WHERE MaLP='Deluxe01' --không được




