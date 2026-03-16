/*
1. Tạo hàm đưa ra tổng số tiền đã nhập sách trong một năm với tham số đầu vào là năm
2. Tạo hàm đưa ra danh sách 5 đầu sách bán chạy nhất trong tháng nào đó (tháng là tham số
đầu vào)

3. Tạo hàm đưa ra danh sách n nhân viên có doanh thu cao nhất trong một năm với n và năm
là tham số đầu vào
4. Tạo hàm đưa ra thông tin Nhân viên sinh nhật trong ngày là tham số nhập vào
5. Tạo hàm đưa ra danh sách tồn trong kho quá 2 năm (nhập nhưng không bán hết trong hai
năm)
6. Tạo hàm với đầu vào là ngày, đầu ra là thông tin các hóa đơn và trị giá của hóa đơn trong
ngày đó
7. Tạo hàm có đầu vào là năm đầu ra là thống kê doanh thu theo từng tháng và cả năm (dùng
roll up)
8. Tạo hàm có đầu vào là sách, đầu ra là số lượng tồn của sách
9. Tạo hàm có đầu vào là mã loại, đầu ra là thông tin sách, số lượng sách nhập, số lượng sách
bán của mỗi sách thuộc mã loại đó
*/
--1
create function cau1a(@year int)
returns int as
begin
return (select SUM(SLNhap*DonGiaNhap) from tSach s join tChiTietHDN hdn on s.MaSach = hdn.MaSach
												join tHoaDonNhap n on n.SoHDN = hdn.SoHDN
	where  YEAR(NgayNhap) = (@year))
end
select dbo.cau1a(2014)
drop function cau1

