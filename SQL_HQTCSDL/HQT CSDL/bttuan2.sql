--1
create function cau1 (@mlt nvarchar(10))
returns table 
as 
	return(
		select SoXe, MaTrongTai, SoLuongVT, NgayDi, NgayDen
		from ChiTietVanTai
		where @mlt = MaLoTrinh
		)

select * from cau1('DN')

--2
create function cau2 (@sx nvarchar(10))
returns table
as 
	return (
	select lt.MaLoTrinh,TenLoTrinh,ThoiGianQD,DonGia from LoTrinh lt join ChiTietVanTai ctvt on ctvt.MaLoTrinh = lt.MaLoTrinh
	where @sx = SoXe
	)

select * from cau2('123')
--3
create function cau3 (@trt int)
returns table  
as
	return (
		select SoXe,TrongTaiQD  from ChiTietVanTai ctvt join TrongTai tt on ctvt.MaTrongTai = tt.MaTrongTai
		where TrongTaiQD >= @trt
		)
select * from cau3(5)
drop function cau3

--4
create function cau4(@tt int,@malt nvarchar(10))
returns table 
as
	return (
		select COUNT(SoXe) as Soluong from (ChiTietVanTai ctvt join TrongTai tt on ctvt.MaTrongTai = tt.MaTrongTai) join LoTrinh lt on ctvt.MaLoTrinh = lt.MaLoTrinh
		where TrongTaiQD >= @tt and @malt = lt.MaLoTrinh
		)
select * from cau4(3,'HN')

--5
create procedure cau5 @mlt nvarchar(10), @sl int output
as
begin
select @sl = COUNT(SoXe) from ChiTietVanTai
where @mlt = MaLoTrinh
end

declare @slg int
exec cau5 'HN',@slg output
print @slg

--6
create procedure cau6 @mltr nvarchar(10),@nam int,@tong money output
as
begin
	select SUM(DonGia) as Sotien from ChiTietVanTai ctvt join LoTrinh lt on ctvt.MaLoTrinh = lt.MaLoTrinh
	where @mltr = lt.MaLoTrinh and @nam = YEAR(NgayDi) and @nam = YEAR(NgayDen)
end

declare @tong money
exec cau6 @mltr =N'PK',@nam = '2014', @tong = @tong output
print @tong
drop procedure cau6

--7
create procedure cau7 @sx nvarchar(10),@nam int, @tien int output
as
begin
	select SUM(DonGia) as SoTien, YEAR(@nam) as Nam from ChiTietVanTai ctvt join LoTrinh lt on ctvt.MaLoTrinh = lt.MaLoTrinh
	where @sx = SoXe and @nam = YEAR(NgayDi) and @nam = YEAR(NgayDen)
end

declare @tien int 
exec cau7 @sx='123', @nam = '2014',@tien = @tien output
print @tien
drop procedure cau7

--8
create procedure cau8 @mtt nvarchar(10), @slgx int output
as
begin
	select COUNT(SoXe) as SoLuongXe from ChiTietVanTai ctvt join TrongTai tt on ctvt.MaTrongTai = tt.MaTrongTai
	where @mtt = ctvt.MaTrongTai and SoLuongVT > TrongTaiQD
end

declare @slgx int
exec cau8 @mtt = '50',@slgx = @slgx output
print @slgx
drop procedure cau8