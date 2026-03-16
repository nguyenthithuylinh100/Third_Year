--ví dụ
CREATE PROCEDURE DiemTrungBinh @mahs nvarchar(5), @dtb float
output
AS
begin
select @dtb=round((toan*2+van*2+ly+hoa)/6, 2) from diem where
MAHS=@mahs
End
declare @tb float
exec DiemTrungBinh '00001', @tb output
print @tb 

/*câu 1 Tạo thủ tục để cập nhật các trường điểm quá trình, điểm thi kết thúc học phần, 
Điểm tổng kết học phần, điểm hệ chữ, điểm hệ 4, của một sinh viên trong bảng */

CREATE PROCEDURE sp_UpdateDiemHocPhan
    @MaSinhVien VARCHAR(10),
    @MaHocPhan VARCHAR(25),
    @MaLopHocPhan VARCHAR(25),
    @DiemQuaTrinh FLOAT,
    @DiemThiKTHP FLOAT
AS
BEGIN
    DECLARE @DiemTKHP FLOAT;
    DECLARE @DiemHeChu NVARCHAR(2);
    DECLARE @DiemHe4 FLOAT;
    DECLARE @TrongSoQT FLOAT;
    DECLARE @TrongSoThi FLOAT;
 
    SELECT 
        @TrongSoQT = TrongSoDiemQuaTrinh,
        @TrongSoThi = TrongSoDiemThiKTHP
    FROM HocPhan
    WHERE MaHocPhan = @MaHocPhan;
 
    -- diem tong ket
    SET @DiemTKHP = @DiemQuaTrinh * @TrongSoQT + @DiemThiKTHP * @TrongSoThi;
 
    -- quy doi he chu va he 4
    IF @DiemTKHP >= 8.5
    BEGIN
        SET @DiemHeChu = 'A';
        SET @DiemHe4 = 4.0;
    END
    ELSE IF @DiemTKHP >= 7.0
    BEGIN
        SET @DiemHeChu = 'B';
        SET @DiemHe4 = 3.0;
    END
    ELSE IF @DiemTKHP >= 5.5
    BEGIN
        SET @DiemHeChu = 'C';
        SET @DiemHe4 = 2.0;
    END
    ELSE IF @DiemTKHP >= 4.0
    BEGIN
        SET @DiemHeChu = 'D';
        SET @DiemHe4 = 1.0;
    END
    ELSE
    BEGIN
        SET @DiemHeChu = 'F';
        SET @DiemHe4 = 0.0;
    END
 
    
    UPDATE LopHocPhan_SinhVien
    SET DiemQuaTrinh = @DiemQuaTrinh,
        DiemThiKTHP = @DiemThiKTHP,
        DiemTKHP = @DiemTKHP,
        DiemHeChu = @DiemHeChu,
        DiemHe4 = @DiemHe4
    WHERE MaSinhVien = @MaSinhVien
      AND MaHocPhan = @MaHocPhan
      AND MaLopHocPhan = @MaLopHocPhan;
END;
GO