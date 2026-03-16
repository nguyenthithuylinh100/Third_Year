--2
create procedure cau2
	@Sdt nvarchar(10),
	@Nam int,
	@SoPhieuDat int output
as
begin
	select @SoPhieuDat = count(PD.MaBooking)
	from PHIEUDAT PD
	join KHACHHANG KH ON PD.MaKH = KH.MaKH
	where KH.DienThoai = @Sdt
	and year(PD.NgayDenDuKien) = @Nam;
end

declare @SL INT;
exec cau2 '0987654321', 2022, @SL output;
print 'So phieu dat: ' + CAST(@SL AS VARCHAR);
--3
create function cau3(@MaBooking nvarchar(10))
returns table
as
return
(
	select PD.MaBooking, PD.NgayDenDuKien, PD.NgayDiDuKien,LP.KieuPhong,CTPD.SLPhong
	from CHITIETPHONGDAT CTPD 
    join PHIEUDAT PD ON PD.MaBooking = CTPD.MaBooking
	join LOAIPHONG LP ON CTPD.MaLP = LP.MaLP
	where PD.MaBooking = @MaBooking
);
GO
	
	SELECT * from cau3('PD0001');
--4
alter table LOAIPHONG
add SLPhong int;

create trigger cau4 on PHONG
after insert, delete, update 
as begin 
	update LOAIPHONG
    set SLPhong = isnull(LP.SLPhong, 0) + ISNULL(I.SL, 0)
    from LOAIPHONG LP
    inner join (
        select MaLP, count(*) as SL
        from inserted
        group by MaLP
    ) as I on LP.MaLP = I.MaLP;

	update LOAIPHONG
    set SLPhong = isnull(LP.SLPhong, 0) - isnull(D.SL, 0)
    from LOAIPHONG LP
    inner join (
        select MaLP, count(*) as SL
        from deleted
        group by MaLP
    ) as D on LP.MaLP = D.MaLP;
end

UPDATE LOAIPHONG
SET SLPhong = (
    SELECT COUNT(*) 
    FROM PHONG 
    WHERE PHONG.MaLP = LOAIPHONG.MaLP
);
SELECT * FROM LOAIPHONG;
SELECT * FROM PHONG;

INSERT INTO PHONG (MaPhong, MaLP, TinhTrang)
VALUES ('P101', 'LP01', 'Trống');
SELECT MaLP, SLPhong FROM LOAIPHONG;

--5
create view cau5
as
	select KH.MaKH, KH.TenKH, KH.DiaChi, KH.DienThoai, PD.MaBooking, PD.TienDatCoc, CTPD.MaLP, CTPD.SLPhong
	from KHACHHANG KH
	inner join PHIEUDAT PD on KH.MaKH = PD.MaKH
	join CHITIETPHONGDAT CTPD on PD.MaBooking = CTPD.MaBooking
	where PD.NgayDenDuKien between '2022-12-12' and '2022-12-19';
select * from cau5
--6
exec sp_addlogin 'TranHuyHiep', '123';
create user TranHuyHiep for login TranHuyHiep;
grant select on cau5 to TranHuyHiep with grant option;
exec sp_addlogin 'PhamVietTrung', '123';
create user PhamVietTrung for login PhamVietTrung;
- - Cấp quyền từ Login TranHuyHiep
grant select on cau5 to PhamVietTrung;
select * from cau5
--7 
create view cau7
as
	select top 3 with ties
	KH.MaKH,
    KH.TenKH,
    sum(CT.SLPhong * LP.Dongiaphong -(CT.SLPhong * LP.Dongiaphong)*PT.KMPhong) AS TongTienTieuDung
	from KHACHHANG KH
	join PHIEUDAT PD on KH.MaKH = PD.MaKH
	join CHITIETPHONGDAT CT on PD.MaBooking = CT.MaBooking
	join LOAIPHONG LP on CT.MaLP = LP.MaLP
	join PHIEUTHUE PT on PT.MaBooking = PD.MaBooking
	group by KH.MaKH, KH.TenKH
	order by sum(CT.SLPhong * LP.Dongiaphong -(CT.SLPhong * LP.Dongiaphong)*PT.KMPhong) desc;

	select * from cau7


--thêm trường số lượng phòng thuê vào phiếu đặt. Tạo trigger cập nhật tự động cho 
--trường mỗi khi thêm sửa xóa một bản ghi ở bảng phiếu thuê

alter table PHIEUDAT
add SLPhongThue int null


update PHIEUDAT
set SLPhongThue = isnull(s.soluong, 0)
from PHIEUDAT p
left join (
    select MaBooking, count(*) as soluong
    from PHIEUTHUE 
    group by MaBooking
) as s on p.MaBooking = s.MaBooking;

create or alter trigger SLPT 
on PHIEUTHUE
for insert, update, delete as
begin
	UPDATE PD
    SET PD.SLPhongThue = PD.SLPhongThue + X.SoLuongThem
    FROM PHIEUDAT PD
    JOIN (
        SELECT MaBooking, COUNT(*) AS SoLuongThem
        FROM inserted
        GROUP BY MaBooking
    ) AS X ON PD.MaBooking = X.MaBooking
	where PD.MaBooking not in (Select MaBooking from deleted);

   
    UPDATE PD
    SET PD.SLPhongThue = PD.SLPhongThue - X.SoLuongBot
    FROM PHIEUDAT PD
    JOIN (
        SELECT MaBooking, COUNT(*) AS SoLuongBot
        FROM deleted
        GROUP BY MaBooking
    ) AS X ON PD.MaBooking = X.MaBooking
	where PD.MaBooking not in (Select MaBooking from inserted)
end

select * from PHIEUTHUE
select * from PHIEUDAT

update PHIEUTHUE
set MaBooking = 'PD0004'
where maPT = 'PT0001'

select * from PHIEUDAT




