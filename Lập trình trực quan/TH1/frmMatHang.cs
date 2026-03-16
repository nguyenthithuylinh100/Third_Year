using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;


namespace TH1
{
    public partial class frmMatHang : Form
    {
        // Các biến toàn cục
        SqlConnection con;      // Kết nối CSDL
        SqlCommand cmd;         // Thực thi câu lệnh SQL
        SqlDataAdapter dap;     // Gắn kết dữ liệu giữa SQL và DataSet
        DataSet ds;             // Chứa dữ liệu tạm tại local

    }
}
