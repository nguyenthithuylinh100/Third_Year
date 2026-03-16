--Tạo hàm có đầu ra là 1 bảng
--Tạo hàm hiển thị ds điểm của từng lớp gồm msv họ điệm, tên, điểm quá trình, điểm thi, điểm tk hp, điểm hệ chữ trong 1 lớp học phần cụ thể với mã lớp học phần và mã học phần là tham số đầu vào
create function DiemLopHP (@maHocPhan varchar(25), @maLopHocPhan varchar(25))
returns table
as
return
	select l.MaSinhVien, s.HoDem, s.Ten, DiemQuaTrinh, DiemThiKTHP, DiemHeChu
	from LopHocPhan_SinhVien l join SinhVien s on l.MaSinhVien=s.MaSinhVien
	where MaHocPhan=@maHocPhan and MaLopHocPhan= @maLopHocPhan

select * from dbo.DiemLopHP('IE3.002.3','1-2-22-QT02')

--Hàm có đầu ra là 1 số nguyên
--Đưa ra số học sinh xuất sắc của 1 lớp trong 1 kỳ học với mã lớp và kỳ học là tham số đầu vào
create or alter function SoSVXuatsac(@maLop varchar(25), @hocKy int)
returns int
begin
	declare @svv int
	select @svv= count(*) from
	(
		select 
		s.MaSinhVien, 
		s.HoDem, 
		s.Ten, 
		sum(l.DiemHe4 * h.SoTinChi) / sum(h.SoTinChi) as DiemTB
	from LopHocPhan_SinhVien l
		join LopHocPhan lhp on l.MaHocPhan = lhp.MaHocPhan 
						   and l.MaLopHocPhan = lhp.MaLopHocPhan 
		join HocPhan h on lhp.MaHocPhan = h.MaHocPhan
		join SinhVien s on l.MaSinhVien = s.MaSinhVien
	where s.MaLop = @maLop
	  and lhp.HocKy = @hocKy
	  and lhp.DotHoc = 1
	group by s.MaSinhVien, s.HoDem, s.Ten
	having sum(l.DiemHe4 * h.SoTinChi) / sum(h.SoTinChi) >=3.6
	) bangphu
	return @svv
end

select dbo.SoSVXuatsac('K62.CNTTVA2',1)
