using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace TH_3_10
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        ProcessDataBase dtBase = new ProcessDataBase();

        // Khi Form load
        private void Form1_Load(object sender, EventArgs e)
        {
            LoadData();
            FormatGrid();
            SetButtonState(true);
        }

        private void LoadData()
        {
            DataTable tb = dtBase.DocBang("SELECT * FROM tblChatLieu");
            dgvChatLieu.DataSource = tb;
        }

        private void FormatGrid()
        {
            dgvChatLieu.Columns[0].HeaderText = "Mã chất liệu";
            dgvChatLieu.Columns[1].HeaderText = "Tên chất liệu";
            dgvChatLieu.Columns[0].Width = 150;
            dgvChatLieu.Columns[1].Width = 250;
            dgvChatLieu.BackgroundColor = Color.LightBlue;
        }

        private void ResetValue()
        {
            txtMaCL.Text = "";
            txtTenCL.Text = "";
            txtMaCL.Enabled = true;
            txtTenCL.Enabled = true;
        }

        // Thiết lập trạng thái các nút
        private void SetButtonState(bool ready)
        {
            // ready = true nghĩa là sẵn sàng chờ chọn dòng hoặc thêm mới
            btnThemMoi.Enabled = ready;
            btnLuu.Enabled = !ready;
            btnSua.Enabled = ready && dgvChatLieu.CurrentRow != null;
            btnXoa.Enabled = ready && dgvChatLieu.CurrentRow != null;
            btnBoQua.Enabled = !ready;
        }

        private void dgvChatLieu_Click(object sender, EventArgs e)
        {
            if (dgvChatLieu.CurrentRow == null) return;

            txtMaCL.Text = dgvChatLieu.CurrentRow.Cells[0].Value.ToString();
            txtTenCL.Text = dgvChatLieu.CurrentRow.Cells[1].Value.ToString();
            txtMaCL.Enabled = false;
            SetButtonState(true);
        }

        private void btnThemMoi_Click(object sender, EventArgs e)
        {
            ResetValue();
            txtMaCL.Focus();
            SetButtonState(false);
        }

        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (txtMaCL.Text.Trim() == "")
            {
                MessageBox.Show("Bạn phải nhập mã chất liệu");
                txtMaCL.Focus();
                return;
            }
            if (txtTenCL.Text.Trim() == "")
            {
                MessageBox.Show("Bạn phải nhập tên chất liệu");
                txtTenCL.Focus();
                return;
            }

            // Kiểm tra trùng mã
            DataTable dtCheck = dtBase.DocBang(
                $"SELECT * FROM tblChatLieu WHERE MaChatLieu = '{txtMaCL.Text.Trim()}'"
            );

            if (dtCheck.Rows.Count > 0)
            {
                MessageBox.Show("Mã chất liệu này đã tồn tại, hãy nhập mã khác!");
                txtMaCL.Focus();
                return;
            }

            // Thêm mới
            dtBase.CapNhatDuLieu(
                $"INSERT INTO tblChatLieu VALUES(N'{txtMaCL.Text}', N'{txtTenCL.Text}')"
            );
            MessageBox.Show("Đã thêm chất liệu mới thành công!");

            LoadData();
            ResetValue();
            SetButtonState(true);
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (txtMaCL.Text.Trim() == "")
            {
                MessageBox.Show("Bạn chưa chọn chất liệu để sửa.");
                return;
            }
            if (txtTenCL.Text.Trim() == "")
            {
                MessageBox.Show("Bạn phải nhập tên chất liệu mới!");
                txtTenCL.Focus();
                return;
            }

            dtBase.CapNhatDuLieu(
                $"UPDATE tblChatLieu SET TenChatLieu = N'{txtTenCL.Text}' WHERE MaChatLieu = '{txtMaCL.Text}'"
            );
            MessageBox.Show("Cập nhật thành công!");

            LoadData();
            ResetValue();
            SetButtonState(true);
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (txtMaCL.Text.Trim() == "")
            {
                MessageBox.Show("Bạn chưa chọn chất liệu để xóa.");
                return;
            }

            if (MessageBox.Show(
                $"Bạn có muốn xóa chất liệu có mã {txtMaCL.Text} không?",
                "Xác nhận",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Question
            ) == DialogResult.Yes)
            {
                dtBase.CapNhatDuLieu(
                    $"DELETE FROM tblChatLieu WHERE MaChatLieu = '{txtMaCL.Text}'"
                );
                MessageBox.Show("Đã xóa thành công!");

                LoadData();
                ResetValue();
                SetButtonState(true);
            }
        }

        private void btnBoQua_Click(object sender, EventArgs e)
        {
            ResetValue();
            SetButtonState(true);
        }

        private void btnThoat_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Bạn có chắc muốn thoát?", "Thoát",
                MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                Close();
            }
        }
    }
}
