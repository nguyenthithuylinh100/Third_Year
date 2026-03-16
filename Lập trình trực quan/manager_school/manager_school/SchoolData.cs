using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;

namespace manager_school
{
    public static class SchoolData
    {
        public static readonly DataSet Data = new DataSet("SchoolDb");

        public static DataTable Students { get; private set; }
        public static DataTable Teachers { get; private set; }
        public static DataTable Courses { get; private set; }
        public static DataTable Departments { get; private set; }
        public static DataTable Classes { get; private set; }
        public static DataTable Rooms { get; private set; }
        public static DataTable Enrollments { get; private set; }
        public static DataTable Grades { get; private set; }

        private static readonly string DataFilePath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "school_data.xml");

        public static void EnsureSchema()
        {
            // Create or attach tables individually to be resilient to existing XML without a full reset
            Students = Data.Tables.Contains("Students") ? Data.Tables["Students"] : new DataTable("Students");
            if (Students.Columns.Count == 0)
            {
                Students.Columns.Add("Id", typeof(string));
                Students.Columns.Add("Name", typeof(string));
                Students.Columns.Add("BirthDate", typeof(DateTime));
                Students.PrimaryKey = new[] { Students.Columns["Id"] };
                Data.Tables.Add(Students);
            }

            Teachers = Data.Tables.Contains("Teachers") ? Data.Tables["Teachers"] : new DataTable("Teachers");
            if (Teachers.Columns.Count == 0)
            {
                Teachers.Columns.Add("Id", typeof(string));
                Teachers.Columns.Add("Name", typeof(string));
                Teachers.Columns.Add("DepartmentId", typeof(string));
                Teachers.PrimaryKey = new[] { Teachers.Columns["Id"] };
                Data.Tables.Add(Teachers);
            }
            // Migrate from old schema if needed: add DepartmentId when missing
            if (!Teachers.Columns.Contains("DepartmentId"))
            {
                Teachers.Columns.Add("DepartmentId", typeof(string));
            }

            Courses = Data.Tables.Contains("Courses") ? Data.Tables["Courses"] : new DataTable("Courses");
            if (Courses.Columns.Count == 0)
            {
                Courses.Columns.Add("Id", typeof(string));
                Courses.Columns.Add("Name", typeof(string));
                Courses.Columns.Add("TeacherId", typeof(string));
                Courses.Columns.Add("RoomId", typeof(string));
                Courses.Columns.Add("Credits", typeof(int));
                Courses.PrimaryKey = new[] { Courses.Columns["Id"] };
                Data.Tables.Add(Courses);
            }
            // Migrate: add RoomId if missing
            if (!Courses.Columns.Contains("RoomId"))
            {
                Courses.Columns.Add("RoomId", typeof(string));
            }

            Departments = Data.Tables.Contains("Departments") ? Data.Tables["Departments"] : new DataTable("Departments");
            if (Departments.Columns.Count == 0)
            {
                Departments.Columns.Add("Id", typeof(string));
                Departments.Columns.Add("Name", typeof(string));
                Departments.PrimaryKey = new[] { Departments.Columns["Id"] };
                Data.Tables.Add(Departments);
            }

            Classes = Data.Tables.Contains("Classes") ? Data.Tables["Classes"] : new DataTable("Classes");
            if (Classes.Columns.Count == 0)
            {
                Classes.Columns.Add("Id", typeof(string));
                Classes.Columns.Add("Name", typeof(string));
                Classes.Columns.Add("DepartmentId", typeof(string));
                Classes.PrimaryKey = new[] { Classes.Columns["Id"] };
                Data.Tables.Add(Classes);
            }

            Rooms = Data.Tables.Contains("Rooms") ? Data.Tables["Rooms"] : new DataTable("Rooms");
            if (Rooms.Columns.Count == 0)
            {
                Rooms.Columns.Add("Id", typeof(string));
                Rooms.Columns.Add("Name", typeof(string));
                Rooms.Columns.Add("Capacity", typeof(int));
                Rooms.PrimaryKey = new[] { Rooms.Columns["Id"] };
                Data.Tables.Add(Rooms);
            }

            Enrollments = Data.Tables.Contains("Enrollments") ? Data.Tables["Enrollments"] : new DataTable("Enrollments");
            if (Enrollments.Columns.Count == 0)
            {
                Enrollments.Columns.Add("Id", typeof(string));
                Enrollments.Columns.Add("StudentId", typeof(string));
                Enrollments.Columns.Add("CourseId", typeof(string));
                Enrollments.Columns.Add("EnrollDate", typeof(DateTime));
                Enrollments.PrimaryKey = new[] { Enrollments.Columns["Id"] };
                Data.Tables.Add(Enrollments);
            }

            Grades = Data.Tables.Contains("Grades") ? Data.Tables["Grades"] : new DataTable("Grades");
            if (Grades.Columns.Count == 0)
            {
                Grades.Columns.Add("Id", typeof(string));
                Grades.Columns.Add("EnrollmentId", typeof(string));
                Grades.Columns.Add("Score", typeof(decimal));
                Grades.PrimaryKey = new[] { Grades.Columns["Id"] };
                Data.Tables.Add(Grades);
            }

            // Relations (create if missing)
            EnsureRelation("FK_Teacher_Courses", Teachers, "Id", Courses, "TeacherId");
            EnsureRelation("FK_Department_Classes", Departments, "Id", Classes, "DepartmentId");
            EnsureRelation("FK_Department_Teachers", Departments, "Id", Teachers, "DepartmentId");
            EnsureRelation("FK_Student_Enrollments", Students, "Id", Enrollments, "StudentId");
            EnsureRelation("FK_Course_Enrollments", Courses, "Id", Enrollments, "CourseId");
            EnsureRelation("FK_Enrollment_Grades", Enrollments, "Id", Grades, "EnrollmentId");
            EnsureRelation("FK_Room_Courses", Rooms, "Id", Courses, "RoomId");
        }

        private static void EnsureRelation(string name, DataTable parent, string parentKey, DataTable child, string childKey)
        {
            if (parent == null || child == null) return;
            if (!Data.Relations.Contains(name))
            {
                DataRelation rel = new DataRelation(name, parent.Columns[parentKey], child.Columns[childKey], false);
                Data.Relations.Add(rel);
            }
        }

        public static void LoadOrInitialize()
        {
            try
            {
                // Initialize database first
                DatabaseHelper.InitializeDatabase();
                
                // Load data from SQL Server
                LoadFromDatabase();
                
                Console.WriteLine("Dữ liệu đã được tải từ SQL Server!");
            }
            catch (Exception ex)
            {
                // Fallback to XML if SQL fails
                Console.WriteLine($"Lỗi kết nối SQL: {ex.Message}");
                Console.WriteLine("Chuyển sang sử dụng file XML...");
                LoadFromXML();
            }
        }

        private static void LoadFromDatabase()
        {
            EnsureSchema();
            
            using (var connection = DatabaseHelper.GetConnection())
            {
                connection.Open();
                
                // Load all tables from database
                LoadTableFromDatabase(connection, "SELECT * FROM Departments", Departments);
                LoadTableFromDatabase(connection, "SELECT * FROM Rooms", Rooms);
                LoadTableFromDatabase(connection, "SELECT * FROM Teachers", Teachers);
                LoadTableFromDatabase(connection, "SELECT * FROM Students", Students);
                LoadTableFromDatabase(connection, "SELECT * FROM Classes", Classes);
                LoadTableFromDatabase(connection, "SELECT * FROM Courses", Courses);
                LoadTableFromDatabase(connection, "SELECT * FROM Enrollments", Enrollments);
                LoadTableFromDatabase(connection, "SELECT * FROM Grades", Grades);
            }
        }

        private static void LoadTableFromDatabase(SqlConnection connection, string query, DataTable table)
        {
            using (var command = new SqlCommand(query, connection))
            using (var adapter = new SqlDataAdapter(command))
            {
                table.Clear();
                adapter.Fill(table);
            }
        }

        private static void LoadFromXML()
        {
            EnsureSchema();
            if (File.Exists(DataFilePath))
            {
                try
                {
                    Data.ReadXml(DataFilePath, XmlReadMode.ReadSchema);
                    Students = Data.Tables["Students"];
                    Teachers = Data.Tables["Teachers"];
                    Courses = Data.Tables["Courses"];
                    Departments = Data.Tables["Departments"];
                    Classes = Data.Tables["Classes"];
                    Rooms = Data.Tables["Rooms"];
                    Enrollments = Data.Tables["Enrollments"];
                    Grades = Data.Tables["Grades"];
                    return;
                }
                catch
                {
                }
            }
            // Seed 5 sample records per table on first run (no existing file)
            SeedSampleData();
        }

        private static void SeedSampleData()
        {
            // Clear any existing rows in tables
            foreach (DataTable t in Data.Tables)
            {
                t.Rows.Clear();
            }

            // Departments (numeric-only ids)
            Departments.Rows.Add("101", "Toán");
            Departments.Rows.Add("102", "Văn");
            Departments.Rows.Add("103", "Lý");
            Departments.Rows.Add("104", "Hóa");
            Departments.Rows.Add("105", "Sinh");

            // Rooms
            Rooms.Rows.Add("201", "P101", 40);
            Rooms.Rows.Add("202", "P102", 35);
            Rooms.Rows.Add("203", "P201", 50);
            Rooms.Rows.Add("204", "P202", 30);
            Rooms.Rows.Add("205", "Hội trường", 100);

            // Teachers
            Teachers.Rows.Add("301", "Nguyễn Văn A", "101");
            Teachers.Rows.Add("302", "Trần Thị B", "102");
            Teachers.Rows.Add("303", "Lê Văn C", "103");
            Teachers.Rows.Add("304", "Phạm Thị D", "104");
            Teachers.Rows.Add("305", "Đặng Văn E", "105");

            // Courses
            Courses.Rows.Add("401", "Giải tích 1", "301", "201", 3);
            Courses.Rows.Add("402", "Văn học VN", "302", "202", 2);
            Courses.Rows.Add("403", "Cơ học", "303", "203", 3);
            Courses.Rows.Add("404", "Hóa đại cương", "304", "204", 3);
            Courses.Rows.Add("405", "Sinh học cơ sở", "305", "205", 2);

            // Students
            Students.Rows.Add("501", "Sinh viên 1", new DateTime(2004, 1, 1));
            Students.Rows.Add("502", "Sinh viên 2", new DateTime(2004, 2, 2));
            Students.Rows.Add("503", "Sinh viên 3", new DateTime(2004, 3, 3));
            Students.Rows.Add("504", "Sinh viên 4", new DateTime(2004, 4, 4));
            Students.Rows.Add("505", "Sinh viên 5", new DateTime(2004, 5, 5));

            // Classes (simple mapping to departments)
            Classes.Rows.Add("601", "Lớp T1", "101");
            Classes.Rows.Add("602", "Lớp V1", "102");
            Classes.Rows.Add("603", "Lớp L1", "103");
            Classes.Rows.Add("604", "Lớp H1", "104");
            Classes.Rows.Add("605", "Lớp S1", "105");

            // Enrollments (student i -> course i)
            Enrollments.Rows.Add("701", "501", "401", new DateTime(2024, 9, 1));
            Enrollments.Rows.Add("702", "502", "402", new DateTime(2024, 9, 1));
            Enrollments.Rows.Add("703", "503", "403", new DateTime(2024, 9, 1));
            Enrollments.Rows.Add("704", "504", "404", new DateTime(2024, 9, 1));
            Enrollments.Rows.Add("705", "505", "405", new DateTime(2024, 9, 1));

            // Grades
            Grades.Rows.Add("801", "701", 8.5m);
            Grades.Rows.Add("802", "702", 7.2m);
            Grades.Rows.Add("803", "703", 9.0m);
            Grades.Rows.Add("804", "704", 6.8m);
            Grades.Rows.Add("805", "705", 8.3m);
        }

        public static void Save()
        {
            try
            {
                // Try to save to SQL Server first
                SaveToDatabase();
                Console.WriteLine("Dữ liệu đã được lưu vào SQL Server!");
            }
            catch (Exception ex)
            {
                // Fallback to XML if SQL fails
                Console.WriteLine($"Lỗi lưu vào SQL: {ex.Message}");
                Console.WriteLine("Lưu vào file XML...");
                SaveToXML();
            }
        }

        private static void SaveToDatabase()
        {
            using (var connection = DatabaseHelper.GetConnection())
            {
                connection.Open();
                
                // Save each table to database
                SaveTableToDatabase(connection, Students, "Students");
                SaveTableToDatabase(connection, Teachers, "Teachers");
                SaveTableToDatabase(connection, Courses, "Courses");
                SaveTableToDatabase(connection, Departments, "Departments");
                SaveTableToDatabase(connection, Classes, "Classes");
                SaveTableToDatabase(connection, Rooms, "Rooms");
                SaveTableToDatabase(connection, Enrollments, "Enrollments");
                SaveTableToDatabase(connection, Grades, "Grades");
            }
        }

        private static void SaveTableToDatabase(SqlConnection connection, DataTable table, string tableName)
        {
            // Clear existing data
            string deleteQuery = $"DELETE FROM {tableName}";
            using (var deleteCommand = new SqlCommand(deleteQuery, connection))
            {
                deleteCommand.ExecuteNonQuery();
            }
            
            // Insert new data
            foreach (DataRow row in table.Rows)
            {
                if (row.RowState == DataRowState.Deleted) continue;
                
                string insertQuery = GetInsertQuery(tableName, row);
                using (var insertCommand = new SqlCommand(insertQuery, connection))
                {
                    AddParameters(insertCommand, row);
                    insertCommand.ExecuteNonQuery();
                }
            }
        }

        private static string GetInsertQuery(string tableName, DataRow row)
        {
            var columns = new System.Collections.Generic.List<string>();
            var parameters = new System.Collections.Generic.List<string>();
            
            foreach (DataColumn column in row.Table.Columns)
            {
                if (!row.IsNull(column))
                {
                    columns.Add(column.ColumnName);
                    parameters.Add($"@{column.ColumnName}");
                }
            }
            
            return $"INSERT INTO {tableName} ({string.Join(", ", columns)}) VALUES ({string.Join(", ", parameters)})";
        }

        private static void AddParameters(SqlCommand command, DataRow row)
        {
            foreach (DataColumn column in row.Table.Columns)
            {
                if (!row.IsNull(column))
                {
                    command.Parameters.AddWithValue($"@{column.ColumnName}", row[column]);
                }
            }
        }

        private static void SaveToXML()
        {
            EnsureSchema();
            Data.WriteXml(DataFilePath, XmlWriteMode.WriteSchema);
        }

        public static int NextId(DataTable table)
        {
            int max = 0;
            foreach (DataRow row in table.Rows)
            {
                if (!row.IsNull("Id"))
                {
                    int val = Convert.ToInt32(row["Id"]);
                    if (val > max) max = val;
                }
            }
            return max + 1;
        }
    }
}


