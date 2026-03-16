Create trigger lop_40hs on dshs for insert, update as
begin
declare @malop nvarchar(4), @ts int
select @malop = MALOP from inserted
select @ts = count(MAHS) from DSHS 
where MALOP = @malop
if(@ts>40)
rollback transaction
end

select malop,count(*) as siso
from DSHS
group  by MALOP


create trigger xoahs on DSHS instead of delete as
begin
declare @mahs nvarchar(5)
select @mahs = mahs from deleted
update dshs set GHICHU = N'Chuyen truong' where @mahs = mahs
end
drop trigger xoahs
delete from DSHS where MAHS = '00008'
select * from DSHS where MAHS = '00008'

