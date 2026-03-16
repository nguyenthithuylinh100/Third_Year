using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;

namespace NguyenThiThuyLinh
{
    public partial class Form1 : Form
    {
        ProcessDataBase dtBase = new ProcessDataBase();

        public Form1()
        {
            InitializeComponent();
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            LoadData();
            cboTheLoai.Items.AddRange(new string[] { "Truyện ngắn", "Thơ", "Tiểu thuyết" });
            FormatGrid();
        }

        private void LoadData()
        {
            dgvSach.DataSource = dtBase.DocBang("SELECT * FROM Sach");

        }

        private void FormatGrid()
        {
            dgvSach.Columns[0].HeaderText = "Mã Sách";
            dgvSach.Columns[1].HeaderText = "Tên Sách";
            dgvSach.Columns[2].HeaderText = "Tác Giả";
            dgvSach.Columns[3].HeaderText = "Ngày Xuất Bản";
            dgvSach.Columns[4].HeaderText = "Thể Loại";
            dgvSach.Columns[5].HeaderText = "Giá";
            dgvSach.Columns[0].Width = 40;
            dgvSach.Columns[1].Width = 100;
            dgvSach.Columns[2].Width = 100;
            dgvSach.Columns[3].Width = 80;
            dgvSach.Columns[4].Width = 50;
            dgvSach.Columns[5].Width = 50;
            dgvSach.BackgroundColor = Color.LightBlue;
        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            // Kiểm tra dữ liệu nhập
            if (txtMaSach.Text == "" || txtTenSach.Text == "" || txtTacGia.Text == "" || cboTheLoai.Text == "" || txtGia.Text == "")
            {
                MessageBox.Show("Vui lòng nhập đầy đủ thông tin!");
                return;
            }

            if (!int.TryParse(txtGia.Text, out int gia))
            {
                MessageBox.Show("Giá phải là số nguyên!");
                return;
            }

            // Kiểm tra mã sách trùng
            DataTable check = dtBase.DocBang($"SELECT * FROM Sach WHERE MaSach = '{txtMaSach.Text}'");
            if (check.Rows.Count > 0)
            {
                MessageBox.Show("Mã sách đã tồn tại!");
                return;
            }

            string sql = $"INSERT INTO Sach VALUES('{txtMaSach.Text}', N'{txtTenSach.Text}', N'{txtTacGia.Text}', '{dtNgayXB.Value:yyyy-MM-dd}', N'{cboTheLoai.Text}', {gia})";
            dtBase.CapNhatDuLieu(sql);
            MessageBox.Show("Thêm sách thành công!");
            LoadData();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (txtMaSach.Text == "")
            {
                MessageBox.Show("Vui lòng chọn sách cần sửa!");
                return;
            }

            if (!int.TryParse(txtGia.Text, out int gia))
            {
                MessageBox.Show("Giá phải là số nguyên!");
                return;
            }

            string sql = $"UPDATE Sach SET TenSach=N'{txtTenSach.Text}', TacGia=N'{txtTacGia.Text}', NgayXuatBan='{dtNgayXB.Value:yyyy-MM-dd}', TheLoai=N'{cboTheLoai.Text}', Gia={gia} WHERE MaSach='{txtMaSach.Text}'";
            dtBase.CapNhatDuLieu(sql);
            MessageBox.Show("Cập nhật thành công!");
            LoadData();
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (txtMaSach.Text == "")
            {
                MessageBox.Show("Vui lòng chọn sách cần xóa!");
                return;
            }

            string sql = $"DELETE FROM Sach WHERE MaSach='{txtMaSach.Text}'";
            dtBase.CapNhatDuLieu(sql);
            MessageBox.Show("Xóa sách thành công!");
            LoadData();
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            string sql = $"SELECT * FROM Sach WHERE TacGia LIKE N'%{txtTimTacGia.Text}%'";
            dgvSach.DataSource = dtBase.DocBang(sql);
        }

        private void dgvSach_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex >= 0)
            {
                txtMaSach.Text = dgvSach.Rows[e.RowIndex].Cells["MaSach"].Value.ToString();
                txtTenSach.Text = dgvSach.Rows[e.RowIndex].Cells["TenSach"].Value.ToString();
                txtTacGia.Text = dgvSach.Rows[e.RowIndex].Cells["TacGia"].Value.ToString();
                dtNgayXB.Value = DateTime.Parse(dgvSach.Rows[e.RowIndex].Cells["NgayXuatBan"].Value.ToString());
                cboTheLoai.Text = dgvSach.Rows[e.RowIndex].Cells["TheLoai"].Value.ToString();
                txtGia.Text = dgvSach.Rows[e.RowIndex].Cells["Gia"].Value.ToString();
            }
        }
    }
}
