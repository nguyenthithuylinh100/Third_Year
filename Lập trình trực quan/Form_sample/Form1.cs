using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace myform
{
    public partial class Form1 : Form
    {
       
        public Form1()
        {
            InitializeComponent();
        }

        // Checkbox sự kiện
        private void checkBox1_CheckedChanged(object sender, EventArgs e) { }
        private void checkBox2_CheckedChanged(object sender, EventArgs e) { }

        // Label click
        private void label1_Click(object sender, EventArgs e) { }

        // RadioButton sự kiện
        private void radioButton3_CheckedChanged(object sender, EventArgs e) { }
        private void rdbTheTinDung_CheckedChanged(object sender, EventArgs e) { }

        // Load form
        private void Form1_Load(object sender, EventArgs e)
        {
            addData();
        }

        // Thêm danh sách môn học vào listbox
        private void addData()
        {
            lstDanhSachMatHang.Items.Add("Kỹ thuật lập trình C#");
            lstDanhSachMatHang.Items.Add("Cơ sở dữ liệu");
            lstDanhSachMatHang.Items.Add("Lập trình Web");
            lstDanhSachMatHang.Items.Add("Lập trình di động");
            lstDanhSachMatHang.Items.Add("Mạng máy tính");
            lstDanhSachMatHang.Items.Add("Hệ điều hành");
            lstDanhSachMatHang.Items.Add("Toán rời rạc");
            lstDanhSachMatHang.Items.Add("Giải tích");
            lstDanhSachMatHang.Items.Add("Xác suất thống kê");
            lstDanhSachMatHang.Items.Add("Triết học Mác - Lênin");
            lstDanhSachMatHang.Items.Add("Tư tưởng Hồ Chí Minh");
        }

        // Double click chọn hàng
        private void lstDanhSachMatHang_MouseDoubleClick(object sender, MouseEventArgs e)
        {
            if (lstDanhSachMatHang.SelectedItem != null)
            {
                string currentItem = lstDanhSachMatHang.SelectedItem.ToString();

                // Tìm xem đã có trong giỏ chưa
                int index = lstHangDatMua.FindString(currentItem);

                if (index == -1)
                {
                    lstHangDatMua.Items.Add(currentItem);
                    MessageBox.Show("Đã thêm mặt hàng " + currentItem + " vào giỏ hàng");
                }
                else
                {
                    MessageBox.Show("Mặt hàng " + currentItem + " đã có trong giỏ hàng");
                }
            }
        }

        // Double click để xóa hàng đã mua
        private void lstHangDatMua_MouseDoubleClick(object sender, MouseEventArgs e)
        {
            int index = lstHangDatMua.SelectedIndex;
            if (index >= 0)
            {
                if (MessageBox.Show("Bạn có chắc muốn xóa mặt hàng này không?",
                    "Xác nhận", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    lstHangDatMua.Items.RemoveAt(index);
                }
            }
        }

        // Hình thức liên lạc
        private string HinhthucLL()
        {
            string a = "";
            if (chbDienThoai.Checked) a += chbDienThoai.Text + " ";
            if (chbFax.Checked) a += chbFax.Text + " ";
            return a;
        }

        // Hình thức thanh toán
        private string ThanhToan()
        {
            string s = "";
            if (rdbTienMat.Checked) s = rdbTienMat.Text;
            else if (rdbSec.Checked) s = rdbSec.Text;
            else if (rdbTheTinDung.Checked) s = rdbTheTinDung.Text;
            return s;
        }

        // Nút đồng ý
        private void btnDongY_Click(object sender, EventArgs e)
        {
            if (txtHoTen.Text.Trim() == "" || txtDienThoai.Text.Trim() == "")
            {
                MessageBox.Show("Bạn chưa nhập đầy đủ thông tin", "Thông báo");
                txtHoTen.Focus();
            }
            else
            {
                string sb = "Khách hàng: " + txtHoTen.Text + "\n";
                sb += "Điện thoại: " + txtDienThoai.Text + "\n";
                sb += "Hình thức liên lạc: " + HinhthucLL() + "\n";
                sb += "Hình thức thanh toán: " + ThanhToan() + "\n";
                sb += "Danh sách hàng đã mua:\n";

                foreach (object item in lstHangDatMua.Items)
                {
                    sb += "- " + item.ToString() + "\n";
                }

                MessageBox.Show(sb, "Thông tin đơn hàng");
            }
        }

        // Nút thoát
        private void btnThoat_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Bạn có chắc chắn muốn thoát?",
                "Xác nhận", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                this.Close();
            }
        }

        private void label3_Click(object sender, EventArgs e)
        {

        }
    }
}

