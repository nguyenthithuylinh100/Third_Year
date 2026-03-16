/*Tạo thủ tục có đầu vào là số điện thoại khách hàng, năm, đầu ra là số lượng phiếu đặt 
của khách hàng đó trong năm đó (năm được tính dựa trên ngày đến dự kiến).*/
--1
CREATE PROCEDURE cau1
    @SoDienThoai NVARCHAR(15),
    @Nam INT,
    @SoLuongPhieuDat INT OUTPUT
AS
BEGIN
    SELECT @SoLuongPhieuDat = COUNT(*)
    FROM KHACHHANG kh JOIN PHIEUDAT pd ON kh.MaKH = pd.MaKH
    WHERE kh.DienThoai = @SoDienThoai AND YEAR(pd.NgayDenDuKien) = @Nam;
END;
--2
CREATE FUNCTION cau2 (@Ngay DATETIME)
RETURNS TABLE
AS
RETURN
(
    SELECT pd.MaBooking, pd.NgayDenDuKien, pd.NgayDiDuKien, lp.KieuPhong, lp.Dongiaphong
    FROM PHIEUDAT pd JOIN CHITIETPHONGDAT ctpd ON pd.MaBooking = ctpd.MaBooking JOIN LOAIPHONG lp ON ctpd.MaLP = lp.MaLP
    WHERE pd.NgayDenDuKien = @Ngay
)
SELECT * FROM cau2('2022-01-09')

--3
ALTER TRIGGER CapNhatSoNgayThue
ON PHIEUTHUE
after INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE PHONG
    SET SoNgayThue =
		Case 
			when  DATEDIFF(day,inserted.Thoigiancheckin,inserted.Thoigiancheckout) = 0 then 1
			when DATEDIFF(day,inserted.Thoigiancheckin,inserted.Thoigiancheckout) > 0 then DATEDIFF(day,inserted.Thoigiancheckin, inserted.Thoigiancheckout)
			else 0
		end
	from PHONG p join PHIEUTHUE pt on p.Maphong = pt.Maphong
		join inserted on inserted.MaBooking = pt.MaBooking
		join deleted on deleted.MaBooking = pt.MaBooking
END;
drop trigger CapNhatSoNgayThue

--create trigger cau3 on PHONG
/*
CREATE TRIGGER [dbo].[UpdateSoNgayThue]
ON [dbo].[PHIEUTHUE]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE PHONG
    SET SoNgayThue = 
        CASE
            WHEN DATEDIFF(day, inserted.ThoiGianCheckin, inserted.ThoiGianCheckout) = 0 THEN 1
            WHEN DATEDIFF(day, inserted.ThoiGianCheckin, inserted.ThoiGianCheckout) > 0 THEN DATEDIFF(day, inserted.ThoiGianCheckin, inserted.ThoiGianCheckout)
            ELSE 0
        END
    FROM PHONG
    INNER JOIN PHIEUTHUE ON PHONG.MaPhong = PHIEUTHUE.MaPhong
    INNER JOIN inserted ON PHIEUTHUE.MaPhieuThue = inserted.MaPhieuThue
    INNER JOIN deleted ON PHIEUTHUE.MaPhieuThue = deleted.MaPhieuThue
END;*/
--4
create view cau4
as
	select kh.MaKH,TenKH,Diachi,Dienthoai,pd.MaBooking,Tiendatcoc,MaLP,SLPhong from KHACHHANG kh join PHIEUDAT pd on kh.MaKH = pd.MaKH
								join CHITIETPHONGDAT ct on ct.MaBooking = pd.MaBooking
	where NgayDenDukien = '2022-12-12' and NgayDiDuKien = '2022-12-19'
select * from cau4
--5
exec sp_addlogin TranHuyHiep,123
use CSDLQLKhachSan
exec sp_adduser TranHuyHiep, TranHuyHiep
grant select on cau4 to TranHuyHiep with grant option

exec sp_addlogin PhamVietTrung,123
use CSDLQLKhachSan
exec sp_adduser PhamVietTrung, PhamVietTrung

--6
CREATE VIEW cau6 AS
SELECT TOP 3 kh.MaKH, SUM(Dongiaphong * SLPhong * SoNgayThue) AS SoTienTieuDung
FROM KHACHHANG kh JOIN PHIEUDAT pd ON kh.MaKH = pd.MaKH
		join CHITIETPHONGDAT ct on ct.MaBooking = pd.MaBooking
			join LOAIPHONG lp on lp.MaLP = ct.MaLP
			join PHONG p on p.MaLP = lp.MaLP
GROUP BY kh.MaKH
ORDER BY SoTienTieuDung DESC;

select * from cau6
