
using Microsoft.EntityFrameworkCore;
using TH_DB.Models.Data; 
using TH_DB.Models.Entities;

namespace TH_DB.Models.Data
{
    public class DbInitializer
    {
        public static void Initialize(IServiceProvider serviceProvider)
        {
            using(var context = new MyDbContext(
                serviceProvider.GetRequiredService<DbContextOptions<MyDbContext>>()))
            {
                context.Database.EnsureCreated();
                if (context.Faculties.Any())
                {
                    return;   // DB has been seeded
                }
                var faculties = new Faculty[]
                {
                    new Faculty{FacultyName="IT"},
                    new Faculty{FacultyName="Economics"},
                    new Faculty{FacultyName="Engineering"}
                };
                foreach (var f in faculties)
                {
                    context.Faculties.Add(f);
                }
                context.SaveChanges();
                var students = new Student[]
                {
                    new Student{FullName="John", DateOfBirth=DateTime.Parse("2000-01-01"),IsMale=true,FacultyId=1},
                    new Student{FullName="Jane", DateOfBirth=DateTime.Parse("2001-02-02"),IsMale=false,FacultyId=2}

                };
                foreach (var s in students)
                {
                    context.Students.Add(s);
                }
                context.SaveChanges();
            }
        }
    }
}
