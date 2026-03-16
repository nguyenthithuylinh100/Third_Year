using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace VD_view
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void Form1_Load(object sender, EventArgs e)
        {

        }

        private void textMa_TextChanged(object sender, EventArgs e)
        {

        }
        List<string> ds = new List<string>();

        private void btnThem_Click(object sender, EventArgs e)
        {
            if (validate() == true)
            {

                if (ds.Contains(textMa.Text.Trim()) == true)
                {
                    MessageBox.Show(textMa.Text + "Mã hàng đã tồn tại");
                }
                else
                {
                    ListViewItem item = new ListViewItem();
                    item.Text = textMa.Text;
                    item.SubItems.Add(textTen.Text);
                    item.SubItems.Add(textSL.Text);
                    listView1.Items.Add(item);
                    ds.Add(textMa.Text.Trim());
                }
            }
            else {                 MessageBox.Show("Vui lòng nhập đủ dữ liệu");
            }
        }
        bool  validate()
        {
            bool kq = true;
            if (textMa.Text.Trim() == "")
            {
                MessageBox.Show("Mã hàng không được để trống");
                kq = false;
            }
            if (textTen.Text.Trim() == "")
            {
                MessageBox.Show("Tên hàng không được để trống");
                kq = false;
            }
            if (textSL.Text.Trim() == "")
            {
                MessageBox.Show("Số lượng không được để trống");
                kq = false;
            }
            else
            {
                try
                {
                    int sl = int.Parse(textSL.Text);
                    if (sl < 0)
                    {
                        MessageBox.Show("Số lượng phải là số dương");
                        kq = false;
                    }
                }
                catch
                {
                    MessageBox.Show("Số lượng phải là số");
                    kq = false;
                }
            }
            return kq;
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (listView1.SelectedItems.Count > 0)
            {
               int i= listView1.SelectedIndices[0];
                if (MessageBox.Show("Bạn có chắc chắn xóa không?", "Xác nhận",
                        MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    listView1.Items.RemoveAt(i);
                    if (i < ds.Count)  // tránh lỗi vượt index
                    {
                        ds.RemoveAt(i);
                    }
                }


            }
        }
        

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (listView1.SelectedItems.Count > 0)
            {
                int i = listView1.SelectedIndices[0];
                if (MessageBox.Show("Bạn có chắc chắn sửa không?", "Xác nhận",
                        MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                    {
                        listView1.Items[i].SubItems[1].Text = textTen.Text;
                        listView1.Items[i].SubItems[2].Text = textSL.Text;
                    }


            }
        }
        

        private void listView1_SelectedIndexChanged(object sender, EventArgs e)
        {
            if(listView1.SelectedItems.Count>0)
            {          
            ListViewItem i= listView1.SelectedItems[0];     //là 1 bảng ghi không phải là 1 số
            textMa.Text = i.Text;
            textTen.Text = i.SubItems[1].Text;
            textSL.Text = i.SubItems[2].Text;
            }
        }
    }
}
