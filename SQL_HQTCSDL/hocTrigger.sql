--trigger sẽ được gọi mỗi khi có thao tác thay đổi thông tin bảng
--Inserted: chứa những trường đã insert | update vào bảng
--Deleted: chứa những trường bị xóa khỏi bảng
--rollback tran --hủy bỏ thay đổi cập nhật bảng

create trigger UTG_InsertGiaoVien 
on dbo.giaovien
for insert, update
as
begin
	print'Trigger2'
end

--Không cho phép xóa thông tin của giáo viên có tuổi lớn hơn 40
create trigger UTG_AbortOlderThan40
on dbo.giaovien
for delete
as
begin
	declare @count int=0

	select @count=count(*) from deleted
	where year(getdate()) -year(deleted.ngsinh)<1

	if(@count>0)
	begin
		print N('Không được xóa người nhỏ hơn 1 tuổi')
		rollback tran
	end
end


--ví dụ tiếp

create trigger tg_them_nhatkybanhang
on nhatkybanhang
	for insert 
as
update mathang
	mathang.soluong=mathang.soluong-inserted.soluong
	from mathang  inner join inserted on mathang.mahang=inserted.mahang
