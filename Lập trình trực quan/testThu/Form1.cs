using System;
using System.Collections.Generic;
using System.Windows.Forms;

namespace testThu
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        // ===== Khi xuất hiện form thì ComboBox chứa các mục 1, 3, 6, 12 =====
        private void AddComboBox()
        {
            cbThoiGianGui.Items.Add("1");
            cbThoiGianGui.Items.Add("3");
            cbThoiGianGui.Items.Add("6");
            cbThoiGianGui.Items.Add("12");
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            AddComboBox();
            this.KeyPreview = true;
        }

        // ===== Chỉ cho phép nhập số vào txtMaKH =====
        private void txtMaKH_KeyPress(object sender, KeyPressEventArgs e)
        {
            if (!Char.IsDigit(e.KeyChar) && !Char.IsControl(e.KeyChar))
                e.Handled = true;
        }

        // ===== Nút Thêm Mới =====
        private void btnThemMoi_Click(object sender, EventArgs e)
        {
            txtMaKH.Clear();
            txtTenKH.Clear();
            txtDiaChi.Clear();
            txtSoTienGui.Clear();
            dtpNgayGui.ResetText();
            cbThoiGianGui.SelectedIndex = -1;
            rdoThuong.Checked = false;
            rdoPhatLoc.Checked = false;
        }

        // ===== Nút Thoát =====
        private void btnThoat_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Bạn có muốn thoát không?", "Thông báo",
                MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                this.Close();
        }

        // ===== Nút Thêm vào danh sách =====
        private void btnThemVaoDS_Click(object sender, EventArgs e)
        {
            int kt = 1;
            if (txtMaKH.TextLength < 6)
            {
                MessageBox.Show("Nhập lại vì mã < 6");
                kt = 0;
            }
            if (txtDiaChi.TextLength == 0 || txtTenKH.TextLength == 0)
            {
                MessageBox.Show("Nhập lại vì tên hoặc địa chỉ rỗng");
                kt = 0;
            }

            double tienlai = 0;
            if (kt == 1)
            {
                // ===== Tính tiền lãi =====
                if (rdoThuong.Checked)
                {
                    if (cbThoiGianGui.Text == "1") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.06;
                    else if (cbThoiGianGui.Text == "3") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.07;
                    else if (cbThoiGianGui.Text == "6") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.08;
                    else if (cbThoiGianGui.Text == "12") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.09;
                }
                else if (rdoPhatLoc.Checked)
                {
                    if (cbThoiGianGui.Text == "1") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.07;
                    else if (cbThoiGianGui.Text == "3") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.08;
                    else if (cbThoiGianGui.Text == "6") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.09;
                    else if (cbThoiGianGui.Text == "12") tienlai = Convert.ToInt32(txtSoTienGui.Text) * 0.1;
                }

                // ===== Thêm vào ListBox để hiển thị =====
                lstDanhSach.Items.Add($"{txtMaKH.Text} | {txtTenKH.Text} | {txtDiaChi.Text} | {dtpNgayGui.Text} | {txtSoTienGui.Text} | {cbThoiGianGui.Text} tháng | {tienlai}");

                // ===== Lưu vào StaticData để Form2 có thể tra cứu =====
                StaticData._NguoiGui.Add(new NguoiGui(
                    Convert.ToInt32(txtMaKH.Text),
                    txtTenKH.Text,
                    txtDiaChi.Text,
                    Convert.ToInt32(txtSoTienGui.Text),
                    dtpNgayGui.Text,
                    cbThoiGianGui.Text,
                    tienlai
                ));
            }
        }

        // ===== Nút Tìm Kiếm (mở Form2) =====
        private void btnTimKiem_Click(object sender, EventArgs e)
        {
            Form2 form2 = new Form2();
            form2.Show();
        }

        private void lstDanhSach_SelectedIndexChanged(object sender, EventArgs e)
        {

        }
    }
}
