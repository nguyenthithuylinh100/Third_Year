create trigger ThanhTien on [dbo].tChiTietHDB
for insert, update as
begin
declare @sohdb nvarchar(10),@dongia money, @masach nvarchar(10)
select @sohdb = sohdb, @masach = masach from inserted
select @dongia = DonGiaBan from tSach where MaSach=@masach
update tChiTietHDB set ThanhTien = SLBan * @dongia where sohdb=@sohdb and MaSach = @masach
end

insert into tChiTietHDB(SoHDB,MaSach,SLBan) values ('HDB01', 'S06',10)
insert into tChiTietHDB(SoHDB,MaSach,SLBan) values ('HDB01', 'S07',10)

select * from tChiTietHDB where SoHDB = 'HDB01'

alter trigger TongTien on [dbo].tChiTietHDB
for insert,update,delete as
begin
declare @slb_in int, @slb_out int, @sohdb_in nvarchar(10), @sohdb_out nvarchar(10) @dongia_in money,@dongia_out money, @masach_in nvarchar(10), @masach_out nvarchar(10)
select  @sohdb_in = SoHDB, @masach_in = MaSach,@slb_in = SLBan from inserted
select  @sohdb_out = SoHDB, @masach_out = MaSach,@slb_out = SLBan from deleted
select @dongia = DonGiaBan from tSach where MaSach=@masach
update tHoaDonBan set tongtien = ISNULL(tongtien,0)+@dongia*@slb  where SoHDB = @sohdb
end 

insert into tChiTietHDB(SoHDB,MaSach,SLBan) values ('HDB13', 'S06',10)
insert into tChiTietHDB(SoHDB,MaSach,SLBan) values ('HDB13', 'S07',10)

--11
create trigger slgTonKhiNhap on tChiTietHDN for insert as
begin
declare @sl int , @masach nvarchar(10)
select @sl = SLNhap, @masach = MaSach from inserted
update tSach set SoLuong = ISNULL(SoLuong,0)+ISNULL(@sl,0) 
where @masach = MaSach
end

create trigger slgTonKhiBan on tChiTietHDB for insert
as
begin
declare @sl int , @masach nvarchar(10)
select @sl = SLBan, @masach = MaSach from inserted
update tSach set SoLuong = ISNULL(Soluong,0)+ISNULL(@sl,0) 
where @masach = MaSach
end

select * from tSach
insert into tChiTietHDN(SoHDN,MaSach,SLNhap) values ('HDN06','S02',10)
insert into tChiTietHDB(SoHDB,MaSach,SLBan) values ('HDB05','S01',10)

