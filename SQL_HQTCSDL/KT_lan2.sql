USE QLGiaiBongDa_NguyenThiThuyLinh_231230824;
GO

--2
CREATE OR ALTER PROCEDURE SD_Cau2
    @MaCLB CHAR(20),
    @sbt INT OUTPUT
AS
BEGIN
    SELECT 
        @sbt = ISNULL(COUNT(T.CauLacBoID), 0)
    FROM TRANDAU_GHIBAN T JOIN CAULACBO C
	ON T.CauLacBoID=C.CauLacBoID
    WHERE T.CAULACBOID = @MaCLB;
END

DECLARE @kq INT;
EXEC SD_Cau2
    @MaCLB = '101',
    @sbt = @kq OUTPUT;

PRINT N'SỐ BÀN THẮNG CỦA CÂU LẠC BỘ LÀ: ' + CAST(@kq AS NVARCHAR(20));


SELECT * FROM TRANDAU_GHIBAN;

--3
CREATE OR ALTER FUNCTION fn_Cau3(@MaCLB CHAR(20))
RETURNS TABLE
AS
RETURN
(
	SELECT  CauThuID, HoVaTen, ViTri, QuocTich, SoAo	
	FROM CAUTHU 
	WHERE 
		CauLacBoID = @MaCLB
);
SELECT * FROM fn_Cau3('101')


--4
ALTER TABLE CAULACBO
ADD SoTranDau INT DEFAULT 0;

update CAULACBO
set SoTranDau = isnull(COUNT(TRANDAUID), 0)
from TRANDAU t
JOIN CAULACBO C ON t.SanVanDongID = C.SanVanDongID;

CREATE OR ALTER TRIGGER trg_Cau4
ON TRANDAU
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    -- Giảm
    UPDATE N
    SET N.SoTranDau = ISNULL(N.SoTranDau, 0) - ISNULL(X.SoLuong, 0)
    FROM CAULACBO N
    JOIN (
        SELECT SanVanDongID, COUNT(*) AS SoLuong
        FROM deleted
        GROUP BY SanVanDongID
    ) AS X ON N.SanVanDongID = X.SanVanDongID;

    -- Tăng 
    UPDATE N
    SET N.SanVanDongID = ISNULL(N.SanVanDongID, 0) + ISNULL(X.SoLuong, 0)
    FROM CAULACBO N
    JOIN (
        SELECT SanVanDongID, COUNT(*) AS SoLuong
        FROM inserted
        GROUP BY SanVanDongID
    ) AS X ON N.SanVanDongID = X.SanVanDongID;
END;
UPDATE TRANDAU
SET SanVanDongID = 'STD01'
WHERE TranDauID = '1';


SELECT * FROM CAULACBO
SELECT * FROM TRANDAU

--lại
CREATE OR ALTER TRIGGER trg_Update_SoTranDau
ON TRANDAU
AFTER INSERT, DELETE
AS
BEGIN
    -- Khi thêm trận đấu -> tăng
    UPDATE Ca
    SET C.SoTranDau = C.SoTranDau + 1
    FROM INSERTED I
    WHERE C.SanVanDongID = I.SanVanDongID;

    -- Khi xóa trận đấu -> giảm 
    UPDATE C
    SET C.SoTranDau = C.SoTranDau - 1
    FROM DELETED I
    WHERE C.SanVanDongID = I.SanVanDongID;
END;
GO


--5
CREATE OR ALTER VIEW v_Cau5
AS
SELECT DISTINCT 
    C.CauLacBoID,
    TenCLB,
    HoVaTen,
    TenSan,
    NgayThiDau,
    ThoiDiemGhiBan
FROM CAUTHU C 
JOIN CAULACBO CL ON CL.CauLacBoID = C.CauLacBoID
JOIN TRANDAU_GHIBAN T ON T.CauLacBoID = C.CauLacBoID
JOIN SANVANDONG S ON S.SanVanDongID = CL.SanVanDongID
JOIN TRANDAU TD ON TD.TranDauID = T.TranDauID
WHERE TenCLB = 'Manchester United';

select * from v_Cau5

--6
create login NguyenThiThuyLinh with password='123';

create user NguyenThiThuyLinh for login NguyenThiThuyLinh;

grant select on CAUTHU to NguyenThiThuyLinh with grant option;



--thêm trường số trận đấu vào clb tạo trigger tự động cập nhật cho trường này