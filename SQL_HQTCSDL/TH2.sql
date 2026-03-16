--1
create or alter trigger trgCau1
on tChiTietHDB
after insert
as begin 
	update c
	set ThanhTien=i.SLBan*DonGiaBan
	from tChiTietHDB c join inserted i on c.SoHDB = i.SoHDB and c.MaSach=i.MaSach
	join tSach s on s.MaSach= c.MaSach
end

insert into tSach(MaSach,TenSach,DonGiaBan) values
('N01', N'Lập trình C++', 50000)

insert into tHoaDonBan (SoHDB,MaNV, NgayBan, MaKH) values
('HDBN01','NV01', '2025-10-14', 'KH01')

-- Bảng chi tiết hóa đơn (trigger sẽ tự tính ThanhTien)
insert into tChiTietHDB (SoHDB, MaSach, SLBan) values
('HDBN01', 'N01', 2);


select * from tChiTietHDB
select * from tHoaDonBan
select * from tSach 

EXEC sp_helptrigger 'tChiTietHDB';

--2
create or alter trigger trgCau2
on tChiTietHDB
after insert,update
as begin 
	update c
	set DonGia=s.DonGiaBan
	from tChiTietHDB c join inserted i on c.SoHDB = i.SoHDB and c.MaSach=i.MaSach
	join tSach s on s.MaSach= c.MaSach
end

insert into tSach(MaSach,TenSach,DonGiaBan) values
('N02', N'Vì sao tôi nhớ anh', 47000)
insert into tChiTietHDB (SoHDB, MaSach, SLBan) values
('HDBN01', 'N02', 2);
update tChiTietHDB set SLBan=3 where maSach='N01'

--3
select *from tKhachHang

create or alter trigger trgCau3
on tHoaDonBan
after insert,delete
as begin 
	update kh
	set kh.SoLuongHD= kh.SoLuongHD + s1.total 
	from tKhachHang kh join ( select maKH, count(SoHDB) as total from inserted group by maKH) as s1
	on kh.maKH=s1.MaKH

	update kh
	set kh.SoLuongHD= kh.SoLuongHD - s2.total 
	from tKhachHang kh join ( select maKH, count(soHDB) as total from deleted group by maKH) as s2
	on kh.maKH=s2.MaKH
end

insert into tHoaDonBan (SoHDB,MaNV, NgayBan, MaKH) values
('HDB32','NV01', '2025-10-14', 'KH01')
delete from tHoaDonBan where SoHDB='HDB32'
INSERT INTO tHoaDonBan(SoHDB, MaKH)
VALUES ('HD032', 'KH01'), ('HD33', 'KH01'), ('HD34', 'KH01');


-- Liệt kê tất cả Trigger trên tHoaDonBan
SELECT 
    name AS TriggerName,
    is_disabled,
    create_date
FROM sys.triggers 
WHERE parent_id = OBJECT_ID('tHoaDonBan');

-- Liệt kê Trigger trên tKhachHang (nếu có ảnh hưởng ngược)
SELECT 
    name AS TriggerName,
    is_disabled
FROM sys.triggers 
WHERE parent_id = OBJECT_ID('tKhachHang');


DROP TRIGGER trg_SLHoaDon  -- Và các tên khác
drop trigger trg_CapNhatSoLuongHD

EXEC sp_helptext 'trg_CapNhatSoLuongHD';


--4
select * from tChiTietHDB
select * from tHoaDonBan
create or alter trigger trgCau4
on tchitiethdb
after insert, update
as
begin
    -- nếu update thì trừ phần cũ đi
    update h
    set h.sosanpham = h.sosanpham - d.tongcu
    from thoadonban h
    join (
        select sohdb, sum(slban) as tongcu
        from deleted
        group by sohdb
    ) as d on h.sohdb = d.sohdb;

    -- sau đó cộng phần mới vào
    update h
    set h.sosanpham = h.sosanpham + i.tongmoi
    from thoadonban h
    join (
        select sohdb, sum(slban) as tongmoi
        from inserted
        group by sohdb
    ) as i on h.sohdb = i.sohdb;
end;

insert into tChiTietHDB (SoHDB, MaSach, SLBan) values
('HDB30', 'N01', 2);
update tChiTietHDB set SLBan=3 where maSach='N01'

