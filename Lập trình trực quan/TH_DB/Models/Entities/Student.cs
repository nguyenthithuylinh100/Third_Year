namespace TH_DB.Models.Entities
{
    public class Student
    {
        public int StudentId { get; set; }
        public string FullName { get; set; }
        public DateTime DateOfBirth { get; set; }
        public bool IsMale { get; set; }
  
        public int FacultyId { get; set; }
        public virtual Faculty? Faculty { get; set; }
    }
}
