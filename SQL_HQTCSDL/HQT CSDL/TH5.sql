use CSDLQLKhachSan
go
--1
create procedure caumot @makh nvarchar(10),@nam int, @slhd int output as
begin
	select COUNT(hd.MaHDTT) as SoLuongHoaDom from KHACHHANG kh join PHIEUDAT pd on kh.MaKH = pd.MaKH
							join HOADONTT hd on hd.MaBooking = pd.MaBooking
	where YEAR(NgayTT) =  @nam and @makh = kh.MaKH;
end
declare @slhd int
exec caumot 'KH0001',2022, @slhd = @slhd output
--2
create function cauhai (@mlp nvarchar(10))
returns table
as return
(
	select lp.MaLP, Kieuphong,Dientich,Dongiaphong,p.Maphong from LOAIPHONG lp join PHONG p on lp.MaLP = p.MaLP
	where @mlp = lp.MaLP

)
select * from cauhai(N'Standard01')
--3
ALTER TRIGGER CapNhatSoLuongPhongDat
ON CHITIETPHONGDAT
after INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE PHIEUDAT
    SET SoLuongPhongDat =  (SELECT SUM(SLPhong) FROM CHITIETPHONGDAT WHERE MaBooking = PHIEUDAT.MaBooking)
    FROM PHIEUDAT
    JOIN inserted ON PHIEUDAT.MaBooking = inserted.MaBooking
    JOIN deleted ON PHIEUDAT.MaBooking = deleted.MaBooking
END
drop trigger CapNhatSoLuongPhongDat
/*
(SELECT count(SLPhong) from PHIEUDAT pd join CHITIETPHONGDAT ct on pd.MaBooking = ct.MaBooking)
END;
(SELECT SUM(SLPhong) FROM CHITIETPHONGDAT WHERE MaBooking = PHIEUDAT.MaBooking)
    FROM PHIEUDAT
    INNER JOIN inserted ON PHIEUDAT.MaBooking = inserted.MaBooking
    INNER JOIN deleted ON PHIEUDAT.MaBooking = deleted.MaBooking*/
--4
create view caubon as
select nv.MaNV,TenNV,MaHDTT,pd.MaBooking,NgayLapHD,NgayTT,PhuongthucTT,NgayDenDukien,NgayDiDuKien from NHANVIEN nv join HOADONTT hd on nv.MaNV = hd.MaNV
		join PHIEUDAT pd on pd.MaBooking = hd.MaBooking
where NgayDenDukien between '2022-12-12' and '2022-12-19'

select * from caubon
--5
exec sp_addlogin NguyenDucThuan,123
use CSDLQLKhachSan
exec sp_adduser NguyenDucThuan, NguyenDucThuan
grant select, insert, update on PHIEUDAT to NguyenDucThuan with grant option

exec sp_addlogin NguyenTienTai,123
use CSDLQLKhachSan
exec sp_adduser NguyenTienTai, NguyenTienTai
--6
alter procedure DS @nambd int, @namkt int as
begin
	select MONTH(NgayTT) as Thang,SUM(Dongiaphong * SLPhong) AS DoanhThu
FROM CHITIETPHONGDAT ct join LOAIPHONG lp on lp.MaLP = ct.MaLP
			join HOADONTT hd on hd.MaBooking = ct.MaBooking
where year(NgayTT) between @nambd and @namkt		
	group by month(NgayTT)
	having sum(Dongiaphong*SLPhong) in (select distinct top 3 sum(Dongiaphong*SLPhong)
										from CHITIETPHONGDAT join LOAIPHONG on CHITIETPHONGDAT.MaLP = LOAIPHONG.MaLP
													join HOADONTT on HOADONTT.MaBooking = CHITIETPHONGDAT.MaBooking
										where year(NgayTT) between @nambd and @namkt
										group by month(NgayTT)
										order by sum(Dongiaphong*SLPhong) desc)
	order by sum(Dongiaphong*SLPhong) desc
end
 exec DS 2020, 2026