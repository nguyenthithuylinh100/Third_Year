using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace manager_school
{
    public static class DatabaseHelper
    {
        private static readonly string ConnectionString = ConfigurationManager.ConnectionStrings["SchoolDB"].ConnectionString;

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        public static void TestConnection()
        {
            using (var connection = GetConnection())
            {
                try
                {
                    connection.Open();
                    Console.WriteLine("Kết nối SQL Server thành công!");
                }
                catch (Exception ex)
                {
                    throw new Exception($"Lỗi kết nối SQL Server: {ex.Message}");
                }
            }
        }

        public static void CreateDatabaseIfNotExists()
        {
            // Connection string without database name
            string masterConnectionString = ConnectionString.Replace("Initial Catalog=SchoolDB;", "");
            
            using (var connection = new SqlConnection(masterConnectionString))
            {
                connection.Open();
                
                // Check if database exists
                string checkDbQuery = "SELECT COUNT(*) FROM sys.databases WHERE name = 'SchoolDB'";
                using (var command = new SqlCommand(checkDbQuery, connection))
                {
                    int dbExists = (int)command.ExecuteScalar();
                    
                    if (dbExists == 0)
                    {
                        // Create database
                        string createDbQuery = "CREATE DATABASE SchoolDB";
                        using (var createCommand = new SqlCommand(createDbQuery, connection))
                        {
                            createCommand.ExecuteNonQuery();
                            Console.WriteLine("Database SchoolDB đã được tạo!");
                        }
                    }
                }
            }
        }

        public static void CreateTablesIfNotExists()
        {
            using (var connection = GetConnection())
            {
                connection.Open();
                
                // Create Departments table
                string createDepartments = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Departments' AND xtype='U')
                    CREATE TABLE Departments (
                        Id NVARCHAR(10) PRIMARY KEY,
                        Name NVARCHAR(100) NOT NULL
                    )";
                
                // Create Rooms table
                string createRooms = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Rooms' AND xtype='U')
                    CREATE TABLE Rooms (
                        Id NVARCHAR(10) PRIMARY KEY,
                        Name NVARCHAR(100) NOT NULL,
                        Capacity INT NOT NULL
                    )";
                
                // Create Teachers table
                string createTeachers = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Teachers' AND xtype='U')
                    CREATE TABLE Teachers (
                        Id NVARCHAR(10) PRIMARY KEY,
                        Name NVARCHAR(100) NOT NULL,
                        DepartmentId NVARCHAR(10) NOT NULL,
                        FOREIGN KEY (DepartmentId) REFERENCES Departments(Id)
                    )";
                
                // Create Students table
                string createStudents = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Students' AND xtype='U')
                    CREATE TABLE Students (
                        Id NVARCHAR(10) PRIMARY KEY,
                        Name NVARCHAR(100) NOT NULL,
                        BirthDate DATE NOT NULL
                    )";
                
                // Create Classes table
                string createClasses = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Classes' AND xtype='U')
                    CREATE TABLE Classes (
                        Id NVARCHAR(10) PRIMARY KEY,
                        Name NVARCHAR(100) NOT NULL,
                        DepartmentId NVARCHAR(10) NOT NULL,
                        FOREIGN KEY (DepartmentId) REFERENCES Departments(Id)
                    )";
                
                // Create Courses table
                string createCourses = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Courses' AND xtype='U')
                    CREATE TABLE Courses (
                        Id NVARCHAR(10) PRIMARY KEY,
                        Name NVARCHAR(100) NOT NULL,
                        TeacherId NVARCHAR(10) NOT NULL,
                        RoomId NVARCHAR(10) NOT NULL,
                        Credits INT NOT NULL,
                        FOREIGN KEY (TeacherId) REFERENCES Teachers(Id),
                        FOREIGN KEY (RoomId) REFERENCES Rooms(Id)
                    )";
                
                // Create Enrollments table
                string createEnrollments = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Enrollments' AND xtype='U')
                    CREATE TABLE Enrollments (
                        Id NVARCHAR(10) PRIMARY KEY,
                        StudentId NVARCHAR(10) NOT NULL,
                        CourseId NVARCHAR(10) NOT NULL,
                        EnrollDate DATE NOT NULL,
                        FOREIGN KEY (StudentId) REFERENCES Students(Id),
                        FOREIGN KEY (CourseId) REFERENCES Courses(Id)
                    )";
                
                // Create Grades table
                string createGrades = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Grades' AND xtype='U')
                    CREATE TABLE Grades (
                        Id NVARCHAR(10) PRIMARY KEY,
                        EnrollmentId NVARCHAR(10) NOT NULL,
                        Score DECIMAL(4,2) NOT NULL,
                        FOREIGN KEY (EnrollmentId) REFERENCES Enrollments(Id)
                    )";
                
                // Execute all create table commands
                string[] createCommands = { 
                    createDepartments, createRooms, createTeachers, createStudents, 
                    createClasses, createCourses, createEnrollments, createGrades 
                };
                
                foreach (string cmd in createCommands)
                {
                    using (var command = new SqlCommand(cmd, connection))
                    {
                        command.ExecuteNonQuery();
                    }
                }
                
                Console.WriteLine("Tất cả các bảng đã được tạo!");
            }
        }

        public static void SeedSampleData()
        {
            using (var connection = GetConnection())
            {
                connection.Open();
                
                // Check if data already exists
                string checkDataQuery = "SELECT COUNT(*) FROM Departments";
                using (var command = new SqlCommand(checkDataQuery, connection))
                {
                    int count = (int)command.ExecuteScalar();
                    if (count > 0)
                    {
                        Console.WriteLine("Dữ liệu mẫu đã tồn tại, bỏ qua việc tạo dữ liệu mẫu.");
                        return;
                    }
                }
                
                // Insert sample data
                string[] insertCommands = {
                    // Departments
                    "INSERT INTO Departments VALUES ('101', N'Toán')",
                    "INSERT INTO Departments VALUES ('102', N'Văn')",
                    "INSERT INTO Departments VALUES ('103', N'Lý')",
                    "INSERT INTO Departments VALUES ('104', N'Hóa')",
                    "INSERT INTO Departments VALUES ('105', N'Sinh')",
                    
                    // Rooms
                    "INSERT INTO Rooms VALUES ('201', N'P101', 40)",
                    "INSERT INTO Rooms VALUES ('202', N'P102', 35)",
                    "INSERT INTO Rooms VALUES ('203', N'P201', 50)",
                    "INSERT INTO Rooms VALUES ('204', N'P202', 30)",
                    "INSERT INTO Rooms VALUES ('205', N'Hội trường', 100)",
                    
                    // Teachers
                    "INSERT INTO Teachers VALUES ('301', N'Nguyễn Văn A', '101')",
                    "INSERT INTO Teachers VALUES ('302', N'Trần Thị B', '102')",
                    "INSERT INTO Teachers VALUES ('303', N'Lê Văn C', '103')",
                    "INSERT INTO Teachers VALUES ('304', N'Phạm Thị D', '104')",
                    "INSERT INTO Teachers VALUES ('305', N'Đặng Văn E', '105')",
                    
                    // Students
                    "INSERT INTO Students VALUES ('501', N'Sinh viên 1', '2004-01-01')",
                    "INSERT INTO Students VALUES ('502', N'Sinh viên 2', '2004-02-02')",
                    "INSERT INTO Students VALUES ('503', N'Sinh viên 3', '2004-03-03')",
                    "INSERT INTO Students VALUES ('504', N'Sinh viên 4', '2004-04-04')",
                    "INSERT INTO Students VALUES ('505', N'Sinh viên 5', '2004-05-05')",
                    
                    // Classes
                    "INSERT INTO Classes VALUES ('601', N'Lớp T1', '101')",
                    "INSERT INTO Classes VALUES ('602', N'Lớp V1', '102')",
                    "INSERT INTO Classes VALUES ('603', N'Lớp L1', '103')",
                    "INSERT INTO Classes VALUES ('604', N'Lớp H1', '104')",
                    "INSERT INTO Classes VALUES ('605', N'Lớp S1', '105')",
                    
                    // Courses
                    "INSERT INTO Courses VALUES ('401', N'Giải tích 1', '301', '201', 3)",
                    "INSERT INTO Courses VALUES ('402', N'Văn học VN', '302', '202', 2)",
                    "INSERT INTO Courses VALUES ('403', N'Cơ học', '303', '203', 3)",
                    "INSERT INTO Courses VALUES ('404', N'Hóa đại cương', '304', '204', 3)",
                    "INSERT INTO Courses VALUES ('405', N'Sinh học cơ sở', '305', '205', 2)",
                    
                    // Enrollments
                    "INSERT INTO Enrollments VALUES ('701', '501', '401', '2024-09-01')",
                    "INSERT INTO Enrollments VALUES ('702', '502', '402', '2024-09-01')",
                    "INSERT INTO Enrollments VALUES ('703', '503', '403', '2024-09-01')",
                    "INSERT INTO Enrollments VALUES ('704', '504', '404', '2024-09-01')",
                    "INSERT INTO Enrollments VALUES ('705', '505', '405', '2024-09-01')",
                    
                    // Grades
                    "INSERT INTO Grades VALUES ('801', '701', 8.5)",
                    "INSERT INTO Grades VALUES ('802', '702', 7.2)",
                    "INSERT INTO Grades VALUES ('803', '703', 9.0)",
                    "INSERT INTO Grades VALUES ('804', '704', 6.8)",
                    "INSERT INTO Grades VALUES ('805', '705', 8.3)"
                };
                
                foreach (string cmd in insertCommands)
                {
                    using (var command = new SqlCommand(cmd, connection))
                    {
                        command.ExecuteNonQuery();
                    }
                }
                
                Console.WriteLine("Dữ liệu mẫu đã được tạo!");
            }
        }

        public static void InitializeDatabase()
        {
            try
            {
                CreateDatabaseIfNotExists();
                CreateTablesIfNotExists();
                SeedSampleData();
                Console.WriteLine("Database đã được khởi tạo thành công!");
            }
            catch (Exception ex)
            {
                throw new Exception($"Lỗi khởi tạo database: {ex.Message}");
            }
        }
    }
}
