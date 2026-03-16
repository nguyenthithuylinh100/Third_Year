using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace testThu
{
    
    // ===== Class NguoiGui (dùng chung với Form1) =====
    public class NguoiGui
    {
        public int MaKH1 { get; set; }
        public string TenKH1 { get; set; }
        public string DiaChi { get; set; }
        public int SoTienGui { get; set; }
        public string NgayGui { get; set; }
        public string ThoiGianGui { get; set; }
        public double Tien1 { get; set; }

        public NguoiGui(int maKH, string tenKH, string diaChi, int soTienGui,
                        string ngayGui, string thoiGianGui, double tien)
        {
            MaKH1 = maKH;
            TenKH1 = tenKH;
            DiaChi = diaChi;
            SoTienGui = soTienGui;
            NgayGui = ngayGui;
            ThoiGianGui = thoiGianGui;
            Tien1 = tien;
        }
    }
}
