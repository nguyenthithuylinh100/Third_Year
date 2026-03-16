using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NguyenThiThuyLinh_231230824.Entities;

namespace NguyenThiThuyLinh_231230824.ViewComponents
{
    public class MenuViewComponent:ViewComponent
    {
        private readonly QlhangHoaContext _db;
        public MenuViewComponent(QlhangHoaContext db)
        {
            _db = db;
        }
        public async Task<IViewComponentResult> InvokeAsync()
        {
            var loai = await _db.LoaiHangs.ToListAsync();
            return View("Menu", loai);
        }
    }
}
