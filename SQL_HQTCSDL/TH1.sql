--Procedure 
--1
create or alter procedure pd_Cau1 
	@maSach nvarchar (20),
	@slHD int output
as begin
	select @slHD= isnull(sum(SLBan), 0) from tChiTietHDB c join tSach s on c.MaSach=s.MaSach
	join tHoaDonBan h on c.SoHDB=h.SoHDB
	where year(ngayBan)=2014 and c.MaSach=@maSach
end
declare @kq int;
exec pd_Cau1
	@maSach='S01',
	@slHD=@kq output;
print N'số lượng sách đó được bán trong năm 2014 là: '+ cast(@kq as nvarchar)

--2
create or alter procedure pd_Cau2 
	@Ngay date,
	@slHD int output,
	@tienBan int output
as begin
	select @slHD= isnull(count(distinct c.SoHDB), 0),
	@tienBan=isnull(sum(soLuong*DonGiaBan),0)
	from tChiTietHDB c join tSach s on c.MaSach=s.MaSach
	join tHoaDonBan h on c.SoHDB=h.SoHDB
	where @Ngay=NgayBan 
end
declare @kq int, @tien int;
exec pd_Cau2
	@Ngay='2014-08-11',
	@slHD=@kq output,
	@tienBan=@tien output;
print N'số lượng hóa đơn và số lượng tiền bán của sách trong ngày 2014-08-11 : '+ cast(@kq as nvarchar) +' và '+cast(@tien as nvarchar)

--3
create or alter procedure pd_Cau3 
	@maNCC nvarchar (20),
	@slSach int output,
	@tienNhap int output
as begin
	select @slSach= isnull(sum(SLNhap), 0),
	@tienNhap=isnull(sum(SLNhap*DonGiaBan),0)
	from tChiTietHDN c join tHoaDonNhap h on c.SoHDN=h.SoHDN
	join tSach s on c.MaSach=s.MaSach
	where @maNCC=maNCC
end
declare @sl int, @tien int;
exec pd_Cau3
	@maNCC='NCC01',
	@slSach=@sl output,
	@tienNhap=@tien output;
print N'số đầu sách và số tiền cửa hàng đã nhập của nhà cung cấp NCC01 là: '+ cast(@sl as nvarchar) +' và '+cast(@tien as nvarchar)

--4
create or alter procedure pd_Cau4 
	@nam int,
	@tienNhap int output,
	@tienBan int output
as begin
	select @tienNhap= isnull(sum(SLNhap*DonGiaBan), 0),
	@tienBan=isnull(sum(SLBan*DonGiaBan),0)
	from tChiTietHDN c join tHoaDonNhap h on c.SoHDN=h.SoHDN
	join tSach s on c.MaSach=s.MaSach
	join tChiTietHDB b on s.MaSach=b.MaSach
	join tHoaDonBan hb on b.SoHDB=hb.SoHDB
	where @nam=year(NgayNhap) and @nam=year(NgayBan) 
end
declare @tienN int, @tienB int;
exec pd_Cau4
	@nam=2014,
	@tienNhap=@tienN output,
	@tienBan=@tienB output;
print N'số tiền nhập hàng, số tiền bán hàng của năm 2014 là: '+ cast(@tienN as nvarchar) +' và '+cast(@tienB as nvarchar)

--5
create or alter procedure pd_Cau5 
	@maNXB nvarchar (20),
	@slSach int output
as begin
	select @slSach=isnull(sum(SoLuong),0)
	from tSach s join tNhaXuatBan n on s.MaNXB=n.MaNXB
	where @maNXB=s.MaNXB 
end
declare @sl int;
exec pd_Cau5
	@maNXB='NXB01',
	@slSach=@sl output;
print N'số lượng sách tồn của nhà xuất bản là: '+ cast(@sl as nvarchar);

--6
create or alter procedure pd_Cau6
	@SoHDN nvarchar(20),
	@MaNV nvarchar(20),
	@NgayNhap date,
	@MaNCC nvarchar(20)
as begin
	begin try
		begin transaction;
		--thêm hóa đơn nhập
		insert into tHoaDonNhap values(@SoHDN, @MaNV, @NgayNhap, @MaNCC );

		--thêm chi tiết hóa đơn nhập
		insert into tChiTietHDN values(@SoHDN, 'S01', 10, 20000), (@SoHDN, 'S02', 20, 30000);

		--nếu không có lỗi, commit
		commit transaction;
		print N'Nhập hóa đơn và chi tiết hóa đơn thành công !'
	end try
	
	begin catch
	--bắt lỗi rollback 
		rollback transaction;
		print N'Lỗi: '+ error_message();
	end catch
end
exec pd_Cau6
	@SoHDN = 'HDN10',
    @NgayNhap = '2024-10-07',
    @MaNCC = 'NCC01',
    @MaNV = 'NV01';
select * from thoadonNhap
select * from tChiTietHDN

--7
create or alter procedure pd_Cau7
	@SoHDB nvarchar(20),
	@MaNV nvarchar(20),
	@NgayBan date,
	@MaKH nvarchar(20),
	@SoLuongHD int =0,
	@SoSanPham int =0,
	@TongTien int =0
as begin
	begin try
		begin transaction;
		--thêm hóa đơn bán
		insert into tHoaDonBan values(@SoHDB, @MaNV, @NgayBan, @MaKH, @SoLuongHD,
	@SoSanPham, @TongTien);

		--thêm chi tiết hóa đơn bán
		insert into tChiTietHDB values(@SoHDB, 'S33', 10,20000, 0, 200000), (@SoHDB, 'S34', 20, 15000, 0, 300000);

		--nếu không có lỗi, commit
		commit transaction;
		print N'Nhập hóa đơn và chi tiết hóa đơn thành công !'
	end try
	
	begin catch
	--bắt lỗi rollback 
		rollback transaction;
		print N'Lỗi: '+ error_message();
	end catch
end
exec pd_Cau7
	@SoHDB = 'HDB33',
    @NgayBan = '2024-10-07',
    @MaKH = 'KH08',
    @MaNV = 'NV01'
select * from tHoaDonBan
SELECT * FROM tChiTietHDB WHERE SoHDB = 'HDB29';
select * from tChiTietHDB


sp_helptext pd_Cau7;

--8
create or alter procedure pd_Cau8
	@nam int,
	@slSachNhap int output,
	@slSachBan int output
as begin
	select @slSachNhap= isnull(sum(SLNhap), 0),
	@slSachBan=isnull(sum(SLBan),0)
	from tChiTietHDN c join tHoaDonNhap h on c.SoHDN=h.SoHDN
	join tSach s on c.MaSach=s.MaSach
	join tChiTietHDB b on s.MaSach=b.MaSach
	join tHoaDonBan hb on b.SoHDB=hb.SoHDB
	where @nam=year(NgayNhap) and @nam=year(NgayBan) 
end
declare @SachN int, @SachB int;
exec pd_Cau8
	@nam=2014,
	@slSachNhap=@SachN output,
	@slSachBan=@SachB output;
print N'số lượng sách nhập, sách bán của năm 2014 là: '+ cast(@SachN as nvarchar) +' và '+cast(@SachB as nvarchar)

--9
create or alter procedure pd_Cau9
	@maSach nvarchar(20),
	@nam int,
	@slSachNhap int output,
	@slSachBan int output
as begin
	select @slSachNhap= isnull(sum(SLNhap), 0),
	@slSachBan=isnull(sum(SLBan),0)
	from tChiTietHDN c join tHoaDonNhap h on c.SoHDN=h.SoHDN
	join tSach s on c.MaSach=s.MaSach
	join tChiTietHDB b on s.MaSach=b.MaSach
	join tHoaDonBan hb on b.SoHDB=hb.SoHDB
	where @nam=year(NgayNhap) and @nam=year(NgayBan) and s.MaSach=@maSach
end
declare @SachN int, @SachB int;
exec pd_Cau9
	@maSach='S01',
	@nam=2014,
	@slSachNhap=@SachN output,
	@slSachBan=@SachB output;
print N'số lượng sách nhập, sách bán của năm 2014 với mã sách S01 là: '+ cast(@SachN as nvarchar) +' và '+cast(@SachB as nvarchar)

--10
create or alter procedure pd_Cau10
	@maKH nvarchar(20),
	@nam int,
	@slSach int output,
	@tienTD int output
as begin
	select @slSach= isnull(sum(SLBan), 0),
	@tienTD=isnull(sum(SLBan*DonGiaBan),0)
	from tChiTietHDB c join tHoaDonBan h on c.SoHDB=h.SoHDB
	join tSach s on c.MaSach=s.MaSach
	where @nam=year(NgayBan) and MaKH=@maKH
end
declare @Sach int, @tien int;
exec pd_Cau10
	@maKH='KH01',
	@nam=2014,
	@slSach=@Sach output,
	@tienTD=@tien output;
print N'số lượng sách đã mua và số lượng tiền tiêu dùng của khách hàng mã KH01 trong năm 2014 là: '+ cast(@Sach as nvarchar) +' và '+cast(@tien as nvarchar)

--11
create or alter procedure pd_Cau11
	@maKH nvarchar(20),
	@nam int,
	@slHDmua int output,
	@tienTD int output
as begin
	select @slHDmua= isnull(count(distinct c.soHDB), 0),
	@tienTD=isnull(sum(SLBan*DonGiaBan),0)
	from tChiTietHDB c join tHoaDonBan h on c.SoHDB=h.SoHDB
	join tSach s on c.MaSach=s.MaSach
	where @nam=year(NgayBan) and MaKH=@maKH
end
declare @HD int, @tien int;
exec pd_Cau11
	@maKH='KH01',
	@nam=2014,
	@slHDmua=@HD output,
	@tienTD=@tien output;
print N'số lượng sách đã mua và số lượng tiền tiêu dùng của khách hàng mã KH01 trong năm 2014 là: '+ cast(@HD as nvarchar) +' và '+cast(@tien as nvarchar)

--1
create or alter function fn_Cau1(@nam int)
returns int
as begin
	declare @dem int
	select @dem= (select sum(SLNhap) 
	from tChiTietHDN c join tHoaDonNhap h on c.SoHDN=h.SoHDN
	where YEAR(ngayNhap)=@nam )
	return @dem
end
select dbo.fn_Cau1(2014)

--2
create or alter function fn_Cau2(@thang int)
returns table
as return
	select top 5 MaSach, sum(SLBan) as TongSoLuongBan 
	from tChiTietHDB c join tHoaDonBan h on c.SoHDB=h.SoHDB
	where month(ngayBan)=@thang 
	group by MaSach
	order by sum(SLBan) desc

select * from dbo.fn_Cau2(8)

--3
create or alter function fn_Cau3(@nam int, @n int)
returns table
as return
	select top (@n) MaNV, sum(SLBan*DonGiaBan) as DoanhThu
	from tChiTietHDB c join tHoaDonBan h on c.SoHDB=h.SoHDB
	join tSach s on s.maSach=c.MaSach
	where year(ngayBan)=@nam 
	group by MaNV
	order by sum(SLBan*DonGiaBan) desc

select * from dbo.fn_Cau3(2014,3)

--4
create or alter function fn_Cau4(@ngaysinh date)
returns table
as return
	select * from tNhanVien where NgaySinh=@ngaysinh 

select * from dbo.fn_Cau4('1990-09-11')

select* from tNhanVien

--5
create or alter function fn_Cau5()
returns table
return
	select c.soHDN,MaSach, year(getdate())-year(ngayNhap) as N'Thời gian trong kho theo năm'
	from tChiTietHDN c join tHoaDonNhap h on c.SoHDN=h.SoHDN
	where year(getdate())-year(ngayNhap)>2

select * from dbo.fn_Cau5()

--6
create or alter function fn_Cau6(@ngay date)
returns table
as return
	select c.SoHDB, sum(SLBan*DonGiaBan) as N'Trị giá hóa đơn',NgayBan
	from tChiTietHDB c join tHoaDonBan h on c.SoHDB=h.SoHDB
	join tSach s on s.maSach=c.maSach 
	group by c.SoHDB, NgayBan
	having NgayBan=@ngay

select * from dbo.fn_Cau6('2014-8-11')
select *from dbo.tHoaDonBan

--7
create or alter function fn_Cau7(@nam int)
returns table
as return
	select month(NgayBan) as Thang, sum(SLBan*DonGiaBan) as N'Trị giá hóa đơn'
	from tChiTietHDB c join tHoaDonBan h on c.SoHDB=h.SoHDB
	join tSach s on s.maSach=c.maSach 
	where year(ngayBan)=@nam
	group by rollup(month(ngayBan))

select * from dbo.fn_Cau7('2014')

--8

create or alter function fn_Cau8(@maSach nvarchar(20))
returns int
begin
	declare @dem int
	select @dem=isnull(sum(s.SoLuong)-sum(c.SLBan),0)
	from tChiTietHDB c join tSach s on s.maSach=c.maSach 
	where s.MaSach=@maSach

	return @dem
end

select dbo.fn_Cau8('S01')

--9
create or alter function fn_Cau9(@maTL nvarchar(20))
returns table
as return 
	select s.maSach, tenSach, TacGia, s.MaTheLoai,MaNXB, DonGiaNhap, DonGiaBan, SoLuong, TrongLuong, Anh, isnull(SLNhap,0) as SLNhap, isnull(SLBan,0) as SLBan
	from tSach s left join (
		select MaSach, sum(SLNhap)as SLNhap
		from tChiTietHDN group by MaSach
	)nhap on s.MaSach=nhap.MaSach
	left join (
		select MaSach, sum(SLBan) as SLBan
		from tChiTietHDB group by MaSach
	)ban on s.MaSach=ban.MaSach
	join tTheLoai t on s.MaTheLoai=t.MaTheLoai
	where t.MaTheLoai=@maTL

select *from dbo.fn_Cau9('TL01')