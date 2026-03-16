using Microsoft.AspNetCore.Mvc;
using TH_DB.Models.Data;
using TH_DB.Models.Entities;
using Microsoft.EntityFrameworkCore;

namespace TH_DB.Controllers
{
    public class StudentController : Controller
    {
        private MyDbContext db;

        public StudentController(MyDbContext context)
        {
            //Declare dependency Injection
            db = context;
        }
        public IActionResult Index()
        {
            List<Student> students = db.Students.Include(s=>s.Faculty).ToList();
            return View(students);
        }
    }
}
