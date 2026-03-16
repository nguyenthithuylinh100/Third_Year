using Microsoft.EntityFrameworkCore;
using TH_DB.Models.Entities;

namespace TH_DB.Models.Data
{
    public class MyDbContext:DbContext
    {
        public MyDbContext(DbContextOptions options) : base(options)
        {
        }


        public DbSet<Faculty> Faculties { get; set; }
        public DbSet<Student> Students { get; set; }
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Faculty>().ToTable(nameof(Faculty));
            modelBuilder.Entity<Student>().ToTable(nameof(Student));
        }
    }
}
