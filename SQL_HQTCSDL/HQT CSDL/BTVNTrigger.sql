--1
create trigger capnhatdtb
on DIEM 
after insert, update
as
begin
	update DIEM
	set DTB = ((DIEM.TOAN + DIEM.VAN) * 2 + DIEM.LY + DIEM.HOA) / 6
	from DIEM join inserted on DIEM.MAHS = inserted.MAHS
end;
--2
create trigger capnhatxeploai
on DIEM
after insert, update
as
begin
	update DIEM
	set XEPLOAI = 
		case 
			when DIEM.DTB >= 5 then 'LenLop'
		else 'LuuBan'
		end
	from DIEM join inserted on inserted.MAHS = DIEM.MAHS
end;
--3
create trigger capnhatxeploai1
on DIEM
after insert, update
as
begin
	declare @DTN float
	update DIEM
	--select MIN(DIEM.TOAN,DIEM.VAN,DIEM.LY,DIEM.HOA) as DTN from DIEM
	set XEPLOAI = 
		case 
			when DIEM.DTB >= 5 and @DTN = MIN(DIEM.TOAN,DIEM.VAN,DIEM.LY,DIEM.HOA) >= 4 then 'LenLop'
		else 'LuuBan'
		end
	from DIEM join inserted on inserted.MAHS = DIEM.MAHS
end;