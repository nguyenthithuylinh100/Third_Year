--1
create view  DSHS10A1
as
select ds.MAHS,HO,TEN,iif(NU=1, N'Nữ', 'Nam') as Gioitinh, TOAN,LY,HOA,VAN,MALOP
from [dbo].DIEM d join [dbo].DSHS ds on d.MAHS = ds.MAHS
where MALOP = N'10A1'
select * from DSHS10A1

create view  DSHS10A2
as
select ds.MAHS,HO,TEN,iif(NU=1, N'Nữ', 'Nam') as Gioitinh, TOAN,LY,HOA,VAN,MALOP
from [dbo].DIEM d join [dbo].DSHS ds on d.MAHS = ds.MAHS
where MALOP = N'10A2'
select * from DSHS10A2

--3



