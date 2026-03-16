USE BT4
Go
CREATE VIEW Ketqua as
select ds.SoBD,Ho,Ten,Phai,(YEAR(getdate())-YEAR(NTNS)) as Tuoi,Toan,Van,AnhVan,ct.DTDuThi, (Toan + Van + AnhVan + DiemUT) as Tong,
case 
	when ((Toan + Van + AnhVan + DiemUT) >=24 and Toan >=7 and Van >=7 and AnhVan >=7) then N'Gioi'
	when ((Toan + Van + AnhVan + DiemUT) >=21 and Toan >=6 and Van >=6 and AnhVan >=6) then N'Kha'
	when ((Toan + Van + AnhVan + DiemUT) >=15 and Toan >=4 and Van >=4 and AnhVan >=4) then N'Trung binh'
	else N'Truot' 
	end as Xeploai
from (DanhSach ds join DiemThi dt on ds.SoBD = dt.SoBD) join ChiTietDT ct on ct.DTDuThi = ds.DTDuThi
select * from Ketqua
drop view Ketqua

create view GIOI as
select ds.SoBD,Ho,Ten,Phai,(YEAR(getdate())-YEAR(NTNS)) as Tuoi,Toan,Van,AnhVan,(Toan + Van + AnhVan + DiemUT) as Tong, DienGiaiDT
from (DanhSach ds join DiemThi dt on ds.SoBD = dt.SoBD) join ChiTietDT ct on ct.DTDuThi = ds.DTDuThi
where((Toan = 10 or Van = 10 or AnhVan = 10) and (Toan + Van + AnhVan + DiemUT) >=25)
select * from GIOI
drop view GIOI


create view DANHSACHDAU as
select SoBD,Ho,Ten,Phai,Tuoi,Toan,Van,AnhVan,Tong,Xeploai from Ketqua
where Xeploai = N'Gioi' or Xeploai = N'Kha' or Xeploai = N'Trung binh'
select * from DANHSACHDAU
drop view DANHSACHDAU

create view HOCSINH as
select SoBD,Ho,Ten,Phai,Tuoi,Toan,Van,AnhVan,Tong,Xeploai from DANHSACHDAU
where Tong = (select MAX(Tong) from DANHSACHDAU)
select * from HOCSINH
drop view HOCSINH

create procedure cau5 @sbd int , @toan real output, @van real output, @av real output,@tong real output 
as
begin
select @toan = Toan,@van = Van,@av = AnhVan ,@tong = Tong from Ketqua 
where @sbd = SoBD
end

declare @t real,@v real,@ava real,@tg real 
exec cau5 1,@t output,@v output ,@ava output, @tg output
print @t
print @v
print @ava
print @tg
drop procedure cau5
--cau 6
create trigger cau6 on danhsach after insert as
begin
	declare @kiemtra int,@dem int = 0
	select @kiemtra = dtduthi from inserted
	select @dem = COUNT(*) from ChiTietDT where @kiemtra = DTDuThi
	if(@dem > 0)
		print 'Hop le'
	else
		begin
			print 'Khong hop le'
			rollback tran
		end
end

declare @sbd int;
select @sbd = MAX(SoBD) from DanhSach
insert into DanhSach(SoBD,Phai,Ho,Ten,DTDuThi) values (@sbd+1,0,'Nguyen Mai',' Trang',4)
select * from DanhSach
drop trigger cau6

--cau7alter trigger cau7 on [dbo].DiemThifor insert, update asbegindeclare @dut real, @sbd int	select @dut = DiemUuTien, @sbd = SoBD from inserted	select @dut = DiemUT from [dbo].ChiTietDT	where DTDuThi = (select DTDuThi from DanhSach where @sbd = SoBD)	update DiemThi	set DiemUuTien = @dut,TongDiem = Toan+Van+AnhVan+@dut	where @sbd = SoBDendinsert into DiemThi values (4,5,6,9,10,null)update DiemThi set Toan = 4, DiemUuTien = 5where SoBD = 150select * from DiemThi where SoBD = 150--cau8create trigger cau8 on DanhSach after delete asbegindeclare @sbd intselect @sbd = SoBD from deleteddelete DiemThi where @sbd = SoBDenddelete DanhSach where SoBD = 151select * from DiemThi where SoBD = 151


