--Bai 1
--1
create or alter trigger tg_CapNhatDiemTB
on Diem
for insert, update
as begin
	IF(UPDATE(TOAN) OR UPDATE(VAN) OR UPDATE(LY) OR UPDATE(HOA))
	update Diem
	set dtb=round(((toan+van)*2+ly+hoa)/6,2)
	from diem 
	where MAHS in (select MAHS from inserted)
end
go 
delete diem where mahs='00002'
insert into diem values('00002',6,7,8,9,null,null)
update diem set toan=1 where MAHS='00003'
go

select * from DIEM;

-- if TRIGGER_NESTLEVEL() > 1 return; (?)

--2

create or alter trigger tg_XetXepLoaii
on DIEM
for insert, update
as begin
	IF(UPDATE (DTB))
	update DIEM
	set XEPLOAI = case when DTB>=5 then N'Lên lớp' else N'Lưu ban' end
	from DIEM 
	where MAHS in (select MAHS from inserted)
end
go 
delete diem where mahs='00002'
insert into diem values('00002',6,7,8,9,null,null)
update diem set toan=2 where MAHS='00003'
go
select * from DIEM

--3
create or alter trigger tg_LoaiHS
on Diem
after insert, update
as
begin
    update d
    set d.XEPLOAI = case 
                       when least(d.Toan, d.Ly, d.Hoa, d.Van) >= 4 
                            and d.DTB > 5 then N'Lên lớp' 
                       else N'Lưu ban' 
                    end
    from DIEM d
    join inserted i on i.MAHS = d.MAHS;
end

go
delete diem where mahs='00002' 
insert into diem values('00002',6,7,8,9,null,null)
update diem set toan=2 where MAHS='00003'
go
select * from DIEM

--4
create or alter trigger tg_CapNhat
on dshs
after delete
as begin
	delete from diem
	where mahs in(select mahs from deleted)
end
go
delete from dshs where mahs='00003'
go
select * from dshs
go
select * from DIEM

insert into dshs values('00003','Hoàng','Tùng','0','2003-3-3','11A2',null,null)

--Bài 2
--1
create table tDoanhThu (
    MaDK      varchar(10)   not null,   -- Mã đăng ký
    LoaiPhong varchar(50)   not null,   -- Loại phòng
    SoNgayO   int           not null,   -- Số ngày ở
    ThucThu   decimal(18,2) not null    -- Thực thu
);
--2
create or alter trigger TuDong_DoanhThu
on [dbo].[tDangKy]
for insert, update
as
begin
    update dt
    set dt.SoNgayO = datediff(day, i.NgayVao, i.NgayRa),
        dt.ThucThu = case 
                        when datediff(day, i.NgayVao, i.NgayRa) < 10 
                            then lp.DonGia * datediff(day, i.NgayVao, i.NgayRa)
                        when datediff(day, i.NgayVao, i.NgayRa) between 10 and 29
                            then lp.DonGia * datediff(day, i.NgayVao, i.NgayRa) * 0.95
                        else
                            lp.DonGia * datediff(day, i.NgayVao, i.NgayRa) * 0.9
                     end
    from tDoanhThu dt
    join inserted i on dt.MaDK = i.MaDK
    join tLoaiPhong lp on i.LoaiPhong = lp.LoaiPhong;

    insert into tDoanhThu(MaDK, LoaiPhong, SoNgayO, ThucThu)
    select 
        i.MaDK,
        i.LoaiPhong,
        datediff(day, i.NgayVao, i.NgayRa),
        case 
            when datediff(day, i.NgayVao, i.NgayRa) < 10 
                then lp.DonGia * datediff(day, i.NgayVao, i.NgayRa)
            when datediff(day, i.NgayVao, i.NgayRa) between 10 and 29
                then lp.DonGia * datediff(day, i.NgayVao, i.NgayRa) * 0.95
            else
                lp.DonGia * datediff(day, i.NgayVao, i.NgayRa) * 0.9
        end
    from inserted i
    join tLoaiPhong lp on i.LoaiPhong = lp.LoaiPhong
    where not exists (select 1 from tDoanhThu dt where dt.MaDK = i.MaDK);
end
delete tDangKy where MaDK='024'
insert into tDangKy values ('024','603','A','2025-1-1','2025-2-12')
update tDangKy set NgayRa='1998-04-30' where madk='001'
select * from tDoanhThu



--3
alter table tDangKy
add DonGia int default 0

create or alter trigger tg_CapNhatDonGia
on tDangKy
for insert, update
as begin
	update dk
	set dk.DonGia= l.DonGia
	from tDangKy dk join tLoaiPhong l on dk.LoaiPhong=l.LoaiPhong
	where madk in (select madk from inserted) 
end
insert into tDangKy values ('022','403','B','2025-2-1','2025-2-28',null)
update tDangKy set sophong='202' where madk='015'
select * from  tDangKy


--4 Thêm trường tổng tiêu dùng (TongTieuDung) vào bảng khách hàng và tính tự động tổng
--tiền khách hàng đã trả cho khách sạn mỗi khi thêm, sửa, xóa bản tDangKy
select * from tKhachHang
select * from tDangKy
select * from tChiTietKH
alter table select * from tKhachHang
add TongTieuDung int default 0
update tKhachHang set TongTieuDung = 0 where TongTieuDung is null;

create or alter trigger TienKhachHangTra
on tDangKy
for insert, update, delete
as begin
	update tKhachHang
	set TongTieuDung=TongTieuDung+ total
	FROM (SELECT i.MaDK,c.LoaiKH ,SUM(DonGia) AS total FROM inserted i join tChiTietKH c on i.MaDK=c.MaDK GROUP BY c.LoaiKH,i.maDK) AS s1
	WHERE tKhachHang.LoaiKH = s1.loaiKH

	update tKhachHang
	set TongTieuDung=TongTieuDung- total
	FROM (SELECT d.MaDK,c.LoaiKH ,SUM(DonGia) AS total FROM deleted d join tChiTietKH c on d.MaDK=c.MaDK GROUP BY c.LoaiKH, d.maDK) AS s1
	WHERE tKhachHang.LoaiKH = s1.loaiKH
end

create or alter trigger TienKhachHangTra
on tDangKy
for insert, update, delete
as
begin
    -- Cộng vào khi insert hoặc update
    update kh
    set kh.TongTieuDung = kh.TongTieuDung + s1.total
    from tKhachHang kh
    join (
        select i.MaDK, c.LoaiKH, sum(dk.DonGia) as total
        from inserted i
        join tDangKy dk on i.MaDK = dk.MaDK
		join tChiTietKH c on i.MaDK=i.MaDK
        group by i.MaDK,c.LoaiKH
    ) s1 on kh.LoaiKH = s1.LoaiKH;

    -- Trừ đi khi delete hoặc update
    update kh
    set kh.TongTieuDung = kh.TongTieuDung - s2.total
    from tKhachHang kh
    join (
        select d.MaDK, c.LoaiKH, sum(dk.DonGia) as total
        from deleted d
        join tDangKy dk on d.MaDK = dk.MaDK
		join tChiTietKH c on d.MaDK=d.MaDK
        group by d.MaDK,c.LoaiKH
    ) s2 on kh.LoaiKH = s2.LoaiKH;
end;


update tChiTietKH set LoaiKH=3 where MaDK='001'
insert into tDangKy values ('025','403','B','2025-2-1','2025-2-28',null,null)


alter table tChiTietKH
add TongTieuDung int 

create or alter trigger TienKhachHangTra on tDangKy
for insert, update, delete as
begin
declare @ma nvarchar(3), @songay int, @dongia int, @loaiphong nvarchar(1), @ma_de 
nvarchar(3), @songay_de int, @loaiphong_de nvarchar(1)
select @ma = MaDK, @songay = datediff(day, NgayVao, NgayRa), @loaiphong =
LoaiPhong from inserted
select @ma_de = MaDK, @songay_de = datediff(day, NgayVao, NgayRa), @loaiphong_de =
LoaiPhong from deleted
select @dongia = DonGia from tLoaiPhong where LoaiPhong = isnull(@loaiphong,
@loaiphong_de)
update tChiTietKH set TongTieuDung = isnull(TongTieuDung, 0) + isnull(@dongia *
@songay, 0) - isnull(@dongia * @songay_de, 0) where MaDK = isnull(@ma, @ma_de)
end

