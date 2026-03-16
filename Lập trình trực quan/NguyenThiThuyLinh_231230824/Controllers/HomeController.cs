using System.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using NguyenThiThuyLinh_231230824.Entities;
using NguyenThiThuyLinh_231230824.Models;

namespace NguyenThiThuyLinh_231230824.Controllers
{
    public class HomeController : Controller
    {
        private readonly QlhangHoaContext _context;
        public HomeController(QlhangHoaContext context)
        {
            _context = context;
        }
        public IActionResult Index()
        {
            var listHangHoa = _context.HangHoas.Where(h => h.Gia >= 100).ToList();
            return View(listHangHoa);
        }

        public IActionResult Privacy()
        {
            return View();
        }

        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
        }

        // Action này nhận yêu cầu từ AJAX
        public IActionResult LocHangTheoLoai(int maloai)
        {
            // Lọc hàng hóa theo mã loại
            var listHangHoa = _context.HangHoas
                                      .Where(h => h.MaLoai == maloai).ToList();

            // Trả về PartialView
            return PartialView("_DanhSachHangHoa", listHangHoa);
        }

    }
}
