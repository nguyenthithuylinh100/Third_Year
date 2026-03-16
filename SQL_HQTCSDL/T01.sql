
--2
select * from  NHANVIEN n join HOADONTT h on n.MaNV=h.MaNV

create or alter procedure pd_Cau2
    @MaNV char(10),
    @Nam int,
    @SoLuongHD int output
as
begin
    select @SoLuongHD = COUNT(*)
    from HOADONTT
    where MaNV = @MaNV
      and year(NgayLapHD) = @Nam;
end;
go

declare @kq int;
exec sp_SoLuongHoaDonNhanVien
	@maNV= 'NV02',
	@nam= 2025,
	@soluongHD= @kq output;
print N'Số lượng hóa đơn của nhân viên N02 sử lý trong năm 2025 là: ' + cast(@kq as nvarchar);

--3
create or alter function fn_Cau3(@maBK char(10) )
returns table
as return
(
	select c.MaDatPhong as [Mã Booking],      
        d.NgayDuKienDen as [Ngày đến dự kiến],
        d.NgayDuKienDi as [Ngày đi dự kiến],
		p.TenLoai as [Kiểu phòng],
        c.SLPhong as [Số lượng phòng]
	from CHITIETPHONGDAT c join PHIEUDAT d on c.MaDatPhong=d.MaDatPhong
	join LOAIPHONG p on p.MaLP=c.MaLP
	where c.MaDatPhong=@maBK
);
select * from fn_Cau3('PD01')

--4
alter table LOAIPHONG add SLPhong int default 0;

update LOAIPHONG
set SLPhong = isnull(s.soluong, 0)
from LOAIPHONG l
left join (
    select MaLP, count(*) as soluong
    from PHONG
    group by MaLP
) as s on l.MaLP = s.MaLP;


create or alter trigger trg_Cau4
on PHONG
after insert, update, delete
as
begin
    -- Thêm hoặc cập nhật
    update L
    set L.SLPhong = L.SLPhong + isnull(S1.SoPhongMoi, 0)
    from LOAIPHONG L
    join (
        select MaLP, count(*) as SoPhongMoi
        from inserted
        group by MaLP
    ) as S1 on L.MaLP = S1.MaLP;

    -- Xóa
    update L
    set L.SLPhong = L.SLPhong - isnull(S2.SoPhongXoa, 0)
    from LOAIPHONG L
    join (
        select MaLP, count(*) as SoPhongXoa
        from deleted
        group by MaLP
    ) as S2 on L.MaLP = S2.MaLP;
end;

select * from PHONG
select * from LOAIPHONG
INSERT INTO PHONG (MaPhong, MaLP) VALUES ('P104', 'LP01');
DELETE FROM PHONG WHERE MaPhong = 'P103';
UPDATE PHONG SET MaLP = 'LP02' WHERE MaPhong = 'P103';


--5
create or alter view v_Cau5
as 
select n.MaNV, HoTenNV, MaHD, NgayTT, h.MaDatPhong, NgayDuKienDen, TenDatPhong, maLP, SLPhong
from NHANVIEN n join HOADONTT h on n.MaNV = h.MaNV
join PHIEUDAT p on p.MaDatPhong= h.MaDatPhong
join CHITIETPHONGDAT c on c.MaDatPhong=h.MaDatPhong
where NgayDuKienDen between '2022-12-12' and '2025-12-19'

select * from PHIEUDAT
select * from v_Cau5

--6
create login NguyenQuocDung with password='123';

use CSDL_QLKhachSan

create user NguyenQuocDung for login NguyenQuocDung;

grant select, insert, update on KHACHHANG to NguyenQuocDung with grant option;



create login NguyenNgocHiep with password='123'; 

create user NguyenNgocHiep for login NguyenNgocHiep;

--trong quyền truy cập của Nguyễn Quốc Dũng tạo query 
grant select, update on KHACHHANG to NguyenNgocHiep;


--7
create or alter view v_Cau7
as
select top 3 k.MaKH, HoTenKH, TenLoai,
case 
    when NgayDuKienDen = NgayDuKienDi then 1 
    else datediff(day, NgayDuKienDen, NgayDuKienDi)
end as N'Số ngày đặt phòng'
from KHACHHANG k join PHIEUDAT p on k.MaKH=p.MaKH
join CHITIETPHONGDAT c on c.MaDatPhong=p.MaDatPhong
join LOAIPHONG l on l.MaLP=c.MaLP
where TenLoai=N'Cao Cấp'
order by datediff(day, NgayDuKienDen, NgayDuKienDi) desc

select * from v_Cau7


	