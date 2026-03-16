using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Forms;

namespace testThu
{
    public partial class Form2 : Form
    {
        // Danh sách khách hàng nhận từ Form1
        private List<NguoiGui> listNguoiGuis = new List<NguoiGui>();

        public Form2()
        {
            InitializeComponent();
            listNguoiGuis = StaticData._NguoiGui;
        }

        private void Form2_Load(object sender, EventArgs e)
        {
            // Không cần xử lý gì thêm ở đây
        }

        // ===== Nút Tìm Kiếm =====
        private void btnTim_Click(object sender, EventArgs e)
        {
            // Kiểm tra nếu người dùng nhập không phải số
            if (!int.TryParse(tbTimKiem.Text, out int maTim))
            {
                lbThongTinTImKiem.Text = "Vui lòng nhập mã khách hàng hợp lệ (số).";
                return;
            }

            // Tìm khách hàng trong danh sách
            var khach = listNguoiGuis.FirstOrDefault(k => k.MaKH1 == maTim);

            if (khach != null)
            {
                lbThongTinTImKiem.Text = "Khách hàng " + khach.TenKH1 +
                                         " phải trả " + khach.Tien1 + " nghìn đồng.";
            }
            else
            {
                lbThongTinTImKiem.Text = "Khách hàng có mã " + tbTimKiem.Text +
                                         " không có trong danh sách.";
            }
        }
    }

   

   
}
