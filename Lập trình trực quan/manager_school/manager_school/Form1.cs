using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace manager_school
{
    public partial class Form1 : Form
    {
        private TabControl tabControl1;
        private TabPage tabStudents;
        private TabPage tabTeachers;
        private TabPage tabCourses;
        private TabPage tabDepartments;
        private TabPage tabClasses;
        private TabPage tabRooms;
        private TabPage tabEnrollments;
        private TabPage tabGrades;
        private TabPage tabSearch;

        private DataGridView gridStudents;
        private DataGridView gridTeachers;
        private DataGridView gridCourses;
        private DataGridView gridDepartments;
        private DataGridView gridClasses;
        private DataGridView gridRooms;
        private DataGridView gridEnrollments;
        private DataGridView gridGrades;
        private DataGridView gridSearch;

        private Panel panelStudentInputs;
        private TextBox txtStudentId;
        private TextBox txtStudentName;
        private DateTimePicker dtpStudentBirth;
        private Button btnStudentAdd;
        private Button btnStudentUpdate;
        private Button btnStudentDelete;
        private Button btnStudentClear;

        private Panel panelTeacherInputs;
        private TextBox txtTeacherId;
        private TextBox txtTeacherName;
        private ComboBox cboTeacherDept;
        private Button btnTeacherAdd;
        private Button btnTeacherUpdate;
        private Button btnTeacherDelete;
        private Button btnTeacherClear;

        private Panel panelCourseInputs;
        private TextBox txtCourseId;
        private TextBox txtCourseName;
        private ComboBox cboCourseTeacher;
        private ComboBox cboCourseRoom;
        private NumericUpDown numCourseCredits;
        private Button btnCourseAdd;
        private Button btnCourseUpdate;
        private Button btnCourseDelete;
        private Button btnCourseClear;

        private Panel panelDepartmentInputs;
        private TextBox txtDepartmentId;
        private TextBox txtDepartmentName;
        private Button btnDepartmentAdd;
        private Button btnDepartmentUpdate;
        private Button btnDepartmentDelete;
        private Button btnDepartmentClear;

        private Panel panelClassInputs;
        private TextBox txtClassId;
        private TextBox txtClassName;
        private ComboBox cboClassDepartment;
        private Button btnClassAdd;
        private Button btnClassUpdate;
        private Button btnClassDelete;
        private Button btnClassClear;

        private Panel panelRoomInputs;
        private TextBox txtRoomId;
        private TextBox txtRoomName;
        private NumericUpDown numRoomCapacity;
        private Button btnRoomAdd;
        private Button btnRoomUpdate;
        private Button btnRoomDelete;
        private Button btnRoomClear;

        private Panel panelEnrollmentInputs;
        private TextBox txtEnrollmentId;
        private ComboBox cboEnrollmentStudent;
        private ComboBox cboEnrollmentCourse;
        private DateTimePicker dtpEnrollmentDate;
        private Button btnEnrollmentAdd;
        private Button btnEnrollmentUpdate;
        private Button btnEnrollmentDelete;
        private Button btnEnrollmentClear;

        private Panel panelGradeInputs;
        private TextBox txtGradeId;
        private ComboBox cboGradeEnrollment;
        private NumericUpDown numGradeScore;
        private Button btnGradeAdd;
        private Button btnGradeUpdate;
        private Button btnGradeDelete;
        private Button btnGradeClear;

        private Panel panelSearchInputs;
        private TextBox txtSearchStudent;
        private TextBox txtSearchStudentId;
        private TextBox txtSearchCourse;
        private TextBox txtSearchTeacher;
        private Button btnSearch;
        private Button btnSearchClear;

        private BindingSource bsStudents = new BindingSource();
        private BindingSource bsTeachers = new BindingSource();
        private BindingSource bsCourses = new BindingSource();
        private BindingSource bsDepartments = new BindingSource();
        private BindingSource bsClasses = new BindingSource();
        private BindingSource bsRooms = new BindingSource();
        private BindingSource bsEnrollments = new BindingSource();
        private BindingSource bsGrades = new BindingSource();

        public Form1()
        {
            InitializeComponent();
            BuildUi();
            BindData();
            WireEvents();
        }

        private void BuildUi()
        {
            this.Text = "Quản lí trường học";
            this.ClientSize = new Size(1000, 600);
            tabControl1 = new TabControl { Dock = DockStyle.Fill };
            tabStudents = new TabPage("Sinh viên");
            tabTeachers = new TabPage("Giáo viên");
            tabCourses = new TabPage("Môn học");
            tabDepartments = new TabPage("Khoa");
            tabClasses = new TabPage("Lớp học");
            tabRooms = new TabPage("Phòng học");
            tabEnrollments = new TabPage("Đăng ký");
            tabGrades = new TabPage("Điểm");
            tabSearch = new TabPage("Tìm kiếm");
            tabControl1.TabPages.AddRange(new[] { tabStudents, tabTeachers, tabCourses, tabDepartments, tabClasses, tabRooms, tabEnrollments, tabGrades, tabSearch });
            this.Controls.Add(tabControl1);

            // Students tab
            panelStudentInputs = new Panel { Dock = DockStyle.Top, Height = 150 };
            var labelSId = new Label { Text = "Mã sinh viên", Location = new Point(10, 15), Size = new Size(90, 20) };
            txtStudentId = new TextBox { Location = new Point(100, 12), Width = 120 };
            var labelSName = new Label { Text = "Tên", Location = new Point(230, 15), Size = new Size(40, 20) };
            txtStudentName = new TextBox { Location = new Point(270, 12), Width = 200 };
            var labelSBirth = new Label { Text = "Ngày sinh", Location = new Point(480, 15), Size = new Size(70, 20) };
            dtpStudentBirth = new DateTimePicker { Location = new Point(550, 12), Width = 200 };
            btnStudentAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnStudentUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnStudentDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnStudentClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(80, 30) };
            panelStudentInputs.Controls.AddRange(new Control[] { labelSId, txtStudentId, labelSName, txtStudentName, labelSBirth, dtpStudentBirth, btnStudentAdd, btnStudentUpdate, btnStudentDelete, btnStudentClear });
            gridStudents = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabStudents.Controls.Add(gridStudents);
            tabStudents.Controls.Add(panelStudentInputs);

            // Teachers tab
            panelTeacherInputs = new Panel { Dock = DockStyle.Top, Height = 150 };
            var labelTId = new Label { Text = "Mã giáo viên", Location = new Point(10, 15), Size = new Size(90, 20) };
            txtTeacherId = new TextBox { Location = new Point(100, 12), Width = 120 };
            var labelTName = new Label { Text = "Tên", Location = new Point(230, 15), Size = new Size(40, 20) };
            txtTeacherName = new TextBox { Location = new Point(270, 12), Width = 200 };
            var labelTDept = new Label { Text = "Khoa", Location = new Point(480, 15), Size = new Size(40, 20) };
            cboTeacherDept = new ComboBox { Location = new Point(520, 12), Width = 200, DropDownStyle = ComboBoxStyle.DropDownList };
            btnTeacherAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnTeacherUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnTeacherDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnTeacherClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(80, 30) };
            panelTeacherInputs.Controls.AddRange(new Control[] { labelTId, txtTeacherId, labelTName, txtTeacherName, labelTDept, cboTeacherDept, btnTeacherAdd, btnTeacherUpdate, btnTeacherDelete, btnTeacherClear });
            gridTeachers = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabTeachers.Controls.Add(gridTeachers);
            tabTeachers.Controls.Add(panelTeacherInputs);

            // Courses tab
            panelCourseInputs = new Panel { Dock = DockStyle.Top, Height = 150 };
            var labelCId = new Label { Text = "Mã môn học", Location = new Point(10, 15), Size = new Size(90, 20) };
            txtCourseId = new TextBox { Location = new Point(100, 12), Width = 120 };
            var labelCName = new Label { Text = "Tên", Location = new Point(230, 15), Size = new Size(40, 20) };
            txtCourseName = new TextBox { Location = new Point(270, 12), Width = 200 };
            var labelCTeacher = new Label { Text = "Giáo viên", Location = new Point(480, 15), Size = new Size(60, 20) };
            cboCourseTeacher = new ComboBox { Location = new Point(540, 12), Width = 180, DropDownStyle = ComboBoxStyle.DropDownList };
            var labelCRoom = new Label { Text = "Phòng", Location = new Point(730, 15), Size = new Size(50, 20) };
            cboCourseRoom = new ComboBox { Location = new Point(780, 12), Width = 140, DropDownStyle = ComboBoxStyle.DropDownList };
            var labelCCredits = new Label { Text = "Số tín chỉ", Location = new Point(10, 100), Size = new Size(70, 20) };
            numCourseCredits = new NumericUpDown { Location = new Point(80, 98), Minimum = 1, Maximum = 10, Width = 80 };
            btnCourseAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnCourseUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnCourseDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnCourseClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(80, 30) };
            panelCourseInputs.Controls.AddRange(new Control[] { labelCId, txtCourseId, labelCName, txtCourseName, labelCTeacher, cboCourseTeacher, labelCRoom, cboCourseRoom, labelCCredits, numCourseCredits, btnCourseAdd, btnCourseUpdate, btnCourseDelete, btnCourseClear });
            gridCourses = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabCourses.Controls.Add(gridCourses);
            tabCourses.Controls.Add(panelCourseInputs);

            // Departments tab
            panelDepartmentInputs = new Panel { Dock = DockStyle.Top, Height = 120 };
            var labelDId = new Label { Text = "Mã khoa", Location = new Point(10, 15), Size = new Size(80, 20) };
            txtDepartmentId = new TextBox { Location = new Point(90, 12), Width = 120 };
            var labelDName = new Label { Text = "Tên khoa", Location = new Point(230, 15), Size = new Size(80, 20) };
            txtDepartmentName = new TextBox { Location = new Point(310, 12), Width = 240 };
            btnDepartmentAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnDepartmentUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnDepartmentDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnDepartmentClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(90, 30) };
            panelDepartmentInputs.Controls.AddRange(new Control[] { labelDId, txtDepartmentId, labelDName, txtDepartmentName, btnDepartmentAdd, btnDepartmentUpdate, btnDepartmentDelete, btnDepartmentClear });
            gridDepartments = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabDepartments.Controls.Add(gridDepartments);
            tabDepartments.Controls.Add(panelDepartmentInputs);

            // Classes tab
            panelClassInputs = new Panel { Dock = DockStyle.Top, Height = 150 };
            var labelClId = new Label { Text = "Mã lớp", Location = new Point(10, 15), Size = new Size(70, 20) };
            txtClassId = new TextBox { Location = new Point(80, 12), Width = 120 };
            var labelClName = new Label { Text = "Tên lớp", Location = new Point(220, 15), Size = new Size(70, 20) };
            txtClassName = new TextBox { Location = new Point(290, 12), Width = 200 };
            var labelClDept = new Label { Text = "Khoa", Location = new Point(510, 15), Size = new Size(40, 20) };
            cboClassDepartment = new ComboBox { Location = new Point(560, 12), Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };
            btnClassAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnClassUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnClassDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnClassClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(90, 30) };
            panelClassInputs.Controls.AddRange(new Control[] { labelClId, txtClassId, labelClName, txtClassName, labelClDept, cboClassDepartment, btnClassAdd, btnClassUpdate, btnClassDelete, btnClassClear });
            gridClasses = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabClasses.Controls.Add(gridClasses);
            tabClasses.Controls.Add(panelClassInputs);

            // Rooms tab
            panelRoomInputs = new Panel { Dock = DockStyle.Top, Height = 140 };
            var labelRId = new Label { Text = "Mã phòng", Location = new Point(10, 15), Size = new Size(80, 20) };
            txtRoomId = new TextBox { Location = new Point(90, 12), Width = 120 };
            var labelRName = new Label { Text = "Tên phòng", Location = new Point(230, 15), Size = new Size(80, 20) };
            txtRoomName = new TextBox { Location = new Point(310, 12), Width = 200 };
            var labelRCap = new Label { Text = "Sức chứa", Location = new Point(530, 15), Size = new Size(70, 20) };
            numRoomCapacity = new NumericUpDown { Location = new Point(600, 12), Minimum = 1, Maximum = 500, Width = 100 };
            btnRoomAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnRoomUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnRoomDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnRoomClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(90, 30) };
            panelRoomInputs.Controls.AddRange(new Control[] { labelRId, txtRoomId, labelRName, txtRoomName, labelRCap, numRoomCapacity, btnRoomAdd, btnRoomUpdate, btnRoomDelete, btnRoomClear });
            gridRooms = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabRooms.Controls.Add(gridRooms);
            tabRooms.Controls.Add(panelRoomInputs);

            // Enrollments tab
            panelEnrollmentInputs = new Panel { Dock = DockStyle.Top, Height = 160 };
            var labelEId = new Label { Text = "Mã đăng ký", Location = new Point(10, 15), Size = new Size(90, 20) };
            txtEnrollmentId = new TextBox { Location = new Point(100, 12), Width = 120 };
            var labelEStu = new Label { Text = "Sinh viên", Location = new Point(230, 15), Size = new Size(70, 20) };
            cboEnrollmentStudent = new ComboBox { Location = new Point(300, 12), Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };
            var labelECourse = new Label { Text = "Môn học", Location = new Point(540, 15), Size = new Size(70, 20) };
            cboEnrollmentCourse = new ComboBox { Location = new Point(610, 12), Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };
            var labelEDate = new Label { Text = "Ngày ĐK", Location = new Point(10, 60), Size = new Size(70, 20) };
            dtpEnrollmentDate = new DateTimePicker { Location = new Point(80, 58), Width = 200 };
            btnEnrollmentAdd = new Button { Text = "Thêm", Location = new Point(300, 56), Size = new Size(80, 30) };
            btnEnrollmentUpdate = new Button { Text = "Sửa", Location = new Point(390, 56), Size = new Size(80, 30) };
            btnEnrollmentDelete = new Button { Text = "Xóa", Location = new Point(480, 56), Size = new Size(80, 30) };
            btnEnrollmentClear = new Button { Text = "Làm mới", Location = new Point(570, 56), Size = new Size(90, 30) };
            panelEnrollmentInputs.Controls.AddRange(new Control[] { labelEId, txtEnrollmentId, labelEStu, cboEnrollmentStudent, labelECourse, cboEnrollmentCourse, labelEDate, dtpEnrollmentDate, btnEnrollmentAdd, btnEnrollmentUpdate, btnEnrollmentDelete, btnEnrollmentClear });
            gridEnrollments = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabEnrollments.Controls.Add(gridEnrollments);
            tabEnrollments.Controls.Add(panelEnrollmentInputs);

            // Grades tab
            panelGradeInputs = new Panel { Dock = DockStyle.Top, Height = 140 };
            var labelGId = new Label { Text = "Mã điểm", Location = new Point(10, 15), Size = new Size(70, 20) };
            txtGradeId = new TextBox { Location = new Point(80, 12), Width = 120 };
            var labelGEnr = new Label { Text = "Đăng ký", Location = new Point(220, 15), Size = new Size(60, 20) };
            cboGradeEnrollment = new ComboBox { Location = new Point(280, 12), Width = 240, DropDownStyle = ComboBoxStyle.DropDownList };
            var labelGScore = new Label { Text = "Điểm", Location = new Point(540, 15), Size = new Size(50, 20) };
            numGradeScore = new NumericUpDown { Location = new Point(590, 12), Minimum = 0, Maximum = 10, DecimalPlaces = 1, Increment = 0.1m, Width = 100 };
            btnGradeAdd = new Button { Text = "Thêm", Location = new Point(10, 60), Size = new Size(80, 30) };
            btnGradeUpdate = new Button { Text = "Sửa", Location = new Point(100, 60), Size = new Size(80, 30) };
            btnGradeDelete = new Button { Text = "Xóa", Location = new Point(190, 60), Size = new Size(80, 30) };
            btnGradeClear = new Button { Text = "Làm mới", Location = new Point(280, 60), Size = new Size(90, 30) };
            panelGradeInputs.Controls.AddRange(new Control[] { labelGId, txtGradeId, labelGEnr, cboGradeEnrollment, labelGScore, numGradeScore, btnGradeAdd, btnGradeUpdate, btnGradeDelete, btnGradeClear });
            gridGrades = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabGrades.Controls.Add(gridGrades);
            tabGrades.Controls.Add(panelGradeInputs);

            // Search tab
            panelSearchInputs = new Panel { Dock = DockStyle.Top, Height = 120 };
            var labelSS = new Label { Text = "Tên SV", Location = new Point(10, 15), Size = new Size(50, 20) };
            txtSearchStudent = new TextBox { Location = new Point(60, 12), Width = 120 };
            var labelSSId = new Label { Text = "Mã SV", Location = new Point(190, 15), Size = new Size(50, 20) };
            txtSearchStudentId = new TextBox { Location = new Point(240, 12), Width = 120 };
            var labelSC = new Label { Text = "Môn học", Location = new Point(370, 15), Size = new Size(60, 20) };
            txtSearchCourse = new TextBox { Location = new Point(430, 12), Width = 120 };
            var labelST = new Label { Text = "Giáo viên", Location = new Point(560, 15), Size = new Size(70, 20) };
            txtSearchTeacher = new TextBox { Location = new Point(630, 12), Width = 120 };
            btnSearch = new Button { Text = "Tìm", Location = new Point(760, 10), Size = new Size(70, 28) };
            btnSearchClear = new Button { Text = "Xóa lọc", Location = new Point(840, 10), Size = new Size(80, 28) };
            panelSearchInputs.Controls.AddRange(new Control[] { labelSS, txtSearchStudent, labelSSId, txtSearchStudentId, labelSC, txtSearchCourse, labelST, txtSearchTeacher, btnSearch, btnSearchClear });
            gridSearch = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false };
            tabSearch.Controls.Add(gridSearch);
            tabSearch.Controls.Add(panelSearchInputs);
        }

        private void BindData()
        {
            SchoolData.LoadOrInitialize();

            bsStudents.DataSource = SchoolData.Students;
            bsTeachers.DataSource = SchoolData.Teachers;
            bsCourses.DataSource = SchoolData.Courses;
            bsDepartments.DataSource = SchoolData.Departments;
            bsClasses.DataSource = SchoolData.Classes;
            bsRooms.DataSource = SchoolData.Rooms;
            bsEnrollments.DataSource = SchoolData.Enrollments;
            bsGrades.DataSource = SchoolData.Grades;

            gridStudents.DataSource = bsStudents;
            gridTeachers.DataSource = bsTeachers;
            gridCourses.DataSource = bsCourses;
            gridDepartments.DataSource = bsDepartments;
            gridClasses.DataSource = bsClasses;
            gridRooms.DataSource = bsRooms;
            gridEnrollments.DataSource = bsEnrollments;
            gridGrades.DataSource = bsGrades;

            cboCourseTeacher.DataSource = bsTeachers;
            cboCourseTeacher.DisplayMember = "Name";
            cboCourseTeacher.ValueMember = "Id";

            cboCourseRoom.DataSource = bsRooms;
            cboCourseRoom.DisplayMember = "Name";
            cboCourseRoom.ValueMember = "Id";

            cboTeacherDept.DataSource = bsDepartments;
            cboTeacherDept.DisplayMember = "Name";
            cboTeacherDept.ValueMember = "Id";

            gridStudents.Columns["Id"].HeaderText = "Mã sinh viên";
            gridStudents.Columns["Name"].HeaderText = "Tên";
            gridStudents.Columns["BirthDate"].HeaderText = "Ngày sinh";

            gridTeachers.Columns["Id"].HeaderText = "Mã giáo viên";
            gridTeachers.Columns["Name"].HeaderText = "Tên";
            gridTeachers.Columns["DepartmentId"].HeaderText = "Mã khoa";

            gridCourses.Columns["Id"].HeaderText = "Mã môn học";
            gridCourses.Columns["Name"].HeaderText = "Tên";
            gridCourses.Columns["TeacherId"].HeaderText = "Mã GV";
            gridCourses.Columns["RoomId"].HeaderText = "Mã phòng";
            gridCourses.Columns["Credits"].HeaderText = "Tín chỉ";

            gridDepartments.Columns["Id"].HeaderText = "Mã khoa";
            gridDepartments.Columns["Name"].HeaderText = "Tên khoa";

            gridClasses.Columns["Id"].HeaderText = "Mã lớp";
            gridClasses.Columns["Name"].HeaderText = "Tên lớp";
            gridClasses.Columns["DepartmentId"].HeaderText = "Mã khoa";

            gridRooms.Columns["Id"].HeaderText = "Mã phòng";
            gridRooms.Columns["Name"].HeaderText = "Tên phòng";
            gridRooms.Columns["Capacity"].HeaderText = "Sức chứa";

            gridEnrollments.Columns["Id"].HeaderText = "Mã đăng ký";
            gridEnrollments.Columns["StudentId"].HeaderText = "Mã SV";
            gridEnrollments.Columns["CourseId"].HeaderText = "Mã MH";
            gridEnrollments.Columns["EnrollDate"].HeaderText = "Ngày ĐK";

            gridGrades.Columns["Id"].HeaderText = "Mã điểm";
            gridGrades.Columns["EnrollmentId"].HeaderText = "Mã ĐK";
            gridGrades.Columns["Score"].HeaderText = "Điểm";

            // Combobox sources
            cboClassDepartment.DataSource = bsDepartments;
            cboClassDepartment.DisplayMember = "Name";
            cboClassDepartment.ValueMember = "Id";

            cboEnrollmentStudent.DataSource = bsStudents;
            cboEnrollmentStudent.DisplayMember = "Name";
            cboEnrollmentStudent.ValueMember = "Id";
            cboEnrollmentCourse.DataSource = bsCourses;
            cboEnrollmentCourse.DisplayMember = "Name";
            cboEnrollmentCourse.ValueMember = "Id";
            cboGradeEnrollment.DataSource = bsEnrollments;
            cboGradeEnrollment.DisplayMember = "Id";
            cboGradeEnrollment.ValueMember = "Id";

            // Data-bind inputs to the current item so typing reflects immediately in the grid
            txtStudentId.DataBindings.Clear();
            txtStudentName.DataBindings.Clear();
            dtpStudentBirth.DataBindings.Clear();
            txtTeacherId.DataBindings.Clear();
            txtTeacherName.DataBindings.Clear();
            cboTeacherDept.DataBindings.Clear();
            txtCourseId.DataBindings.Clear();
            txtCourseName.DataBindings.Clear();
            cboCourseTeacher.DataBindings.Clear();
            numCourseCredits.DataBindings.Clear();

            txtStudentId.DataBindings.Add(new Binding("Text", bsStudents, "Id", true, DataSourceUpdateMode.OnPropertyChanged));
            txtStudentName.DataBindings.Add(new Binding("Text", bsStudents, "Name", true, DataSourceUpdateMode.OnPropertyChanged));
            dtpStudentBirth.DataBindings.Add(new Binding("Value", bsStudents, "BirthDate", true, DataSourceUpdateMode.OnPropertyChanged));

            txtTeacherId.DataBindings.Add(new Binding("Text", bsTeachers, "Id", true, DataSourceUpdateMode.OnPropertyChanged));
            txtTeacherName.DataBindings.Add(new Binding("Text", bsTeachers, "Name", true, DataSourceUpdateMode.OnPropertyChanged));
            cboTeacherDept.DataBindings.Add(new Binding("SelectedValue", bsTeachers, "DepartmentId", true, DataSourceUpdateMode.OnPropertyChanged));

            txtCourseId.DataBindings.Add(new Binding("Text", bsCourses, "Id", true, DataSourceUpdateMode.OnPropertyChanged));
            txtCourseName.DataBindings.Add(new Binding("Text", bsCourses, "Name", true, DataSourceUpdateMode.OnPropertyChanged));
            cboCourseTeacher.DataBindings.Add(new Binding("SelectedValue", bsCourses, "TeacherId", true, DataSourceUpdateMode.OnPropertyChanged));
            numCourseCredits.DataBindings.Add(new Binding("Value", bsCourses, "Credits", true, DataSourceUpdateMode.OnPropertyChanged));
        }

        private void WireEvents()
        {
            this.FormClosing += Form1_FormClosing;

            // Add SelectionChanged events
            gridStudents.SelectionChanged += gridStudents_SelectionChanged;
            gridTeachers.SelectionChanged += gridTeachers_SelectionChanged;
            gridCourses.SelectionChanged += gridCourses_SelectionChanged;
            gridDepartments.SelectionChanged += gridDepartments_SelectionChanged;
            gridClasses.SelectionChanged += gridClasses_SelectionChanged;
            gridRooms.SelectionChanged += gridRooms_SelectionChanged;
            gridEnrollments.SelectionChanged += gridEnrollments_SelectionChanged;
            gridGrades.SelectionChanged += gridGrades_SelectionChanged;

            btnStudentAdd.Click += btnStudentAdd_Click;
            btnStudentUpdate.Click += btnStudentUpdate_Click;
            btnStudentDelete.Click += btnStudentDelete_Click;
            btnStudentClear.Click += btnStudentClear_Click;

            btnTeacherAdd.Click += btnTeacherAdd_Click;
            btnTeacherUpdate.Click += btnTeacherUpdate_Click;
            btnTeacherDelete.Click += btnTeacherDelete_Click;
            btnTeacherClear.Click += btnTeacherClear_Click;

            btnCourseAdd.Click += btnCourseAdd_Click;
            btnCourseUpdate.Click += btnCourseUpdate_Click;
            btnCourseDelete.Click += btnCourseDelete_Click;
            btnCourseClear.Click += btnCourseClear_Click;

            btnDepartmentAdd.Click += btnDepartmentAdd_Click;
            btnDepartmentUpdate.Click += btnDepartmentUpdate_Click;
            btnDepartmentDelete.Click += btnDepartmentDelete_Click;
            btnDepartmentClear.Click += btnDepartmentClear_Click;

            btnClassAdd.Click += btnClassAdd_Click;
            btnClassUpdate.Click += btnClassUpdate_Click;
            btnClassDelete.Click += btnClassDelete_Click;
            btnClassClear.Click += btnClassClear_Click;

            btnRoomAdd.Click += btnRoomAdd_Click;
            btnRoomUpdate.Click += btnRoomUpdate_Click;
            btnRoomDelete.Click += btnRoomDelete_Click;
            btnRoomClear.Click += btnRoomClear_Click;

            btnEnrollmentAdd.Click += btnEnrollmentAdd_Click;
            btnEnrollmentUpdate.Click += btnEnrollmentUpdate_Click;
            btnEnrollmentDelete.Click += btnEnrollmentDelete_Click;
            btnEnrollmentClear.Click += btnEnrollmentClear_Click;

            btnGradeAdd.Click += btnGradeAdd_Click;
            btnGradeUpdate.Click += btnGradeUpdate_Click;
            btnGradeDelete.Click += btnGradeDelete_Click;
            btnGradeClear.Click += btnGradeClear_Click;

            btnSearch.Click += btnSearch_Click;
            btnSearchClear.Click += btnSearchClear_Click;
        }

        private void Form1_FormClosing(object sender, FormClosingEventArgs e)
        {
            SchoolData.Save();
        }

        // Students
        private void gridStudents_SelectionChanged(object sender, EventArgs e)
        {
            DataRowView current = bsStudents.Current as DataRowView;
            RefreshStudentInputs(current);
        }

        private void RefreshStudentInputs(DataRowView row)
        {
            if (row == null)
            {
                txtStudentId.Text = string.Empty;
                txtStudentName.Text = string.Empty;
                dtpStudentBirth.Value = DateTime.Today;
                return;
            }
            txtStudentId.Text = Convert.ToString(row["Id"]);
            txtStudentName.Text = Convert.ToString(row["Name"]);
            DateTime birth = row["BirthDate"] == DBNull.Value ? DateTime.Today : Convert.ToDateTime(row["BirthDate"]);
            dtpStudentBirth.Value = birth;
        }

        private void btnStudentAdd_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtStudentName.Text)) { MessageBox.Show("Nhập tên sinh viên"); return; }
            string id = txtStudentId.Text.Trim();
            if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã sinh viên chỉ gồm chữ số"); return; }
            // uniqueness check
            DataRow found = SchoolData.Students.Rows.Find(id);
            if (found != null) { MessageBox.Show("Mã sinh viên đã tồn tại"); return; }
            SchoolData.Students.Rows.Add(id, txtStudentName.Text.Trim(), dtpStudentBirth.Value.Date);
            bsStudents.ResetBindings(false);
            SelectRowById(gridStudents, id);
        }

        private void btnStudentUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsStudents.Current as DataRowView;
            if (current == null) return;
            if (string.IsNullOrWhiteSpace(txtStudentName.Text)) { MessageBox.Show("Nhập tên sinh viên"); return; }
            // handle ID change with uniqueness check
            string newId = txtStudentId.Text.Trim();
            string currentId = Convert.ToString(current["Id"]);
            if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã sinh viên chỉ gồm chữ số"); return; }
            if (newId != currentId)
            {
                if (SchoolData.Students.Rows.Find(newId) != null) { MessageBox.Show("Mã sinh viên đã tồn tại"); return; }
                current["Id"] = newId;
            }
            current["Name"] = txtStudentName.Text.Trim();
            current["BirthDate"] = dtpStudentBirth.Value.Date;
            bsStudents.ResetCurrentItem();
        }

        private void btnStudentDelete_Click(object sender, EventArgs e)
        {
            DataRowView current = bsStudents.Current as DataRowView;
            if (current == null) return;
            if (MessageBox.Show("Xóa sinh viên này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes)
            {
                current.Delete();
            }
        }

        private void btnStudentClear_Click(object sender, EventArgs e)
        {
            bsStudents.Position = -1;
            RefreshStudentInputs(null);
        }

        // Teachers
        private void gridTeachers_SelectionChanged(object sender, EventArgs e)
        {
            DataRowView current = bsTeachers.Current as DataRowView;
            RefreshTeacherInputs(current);
        }

        private void RefreshTeacherInputs(DataRowView row)
        {
            if (row == null)
            {
                txtTeacherId.Text = string.Empty;
                txtTeacherName.Text = string.Empty;
                if (cboTeacherDept.Items.Count > 0) cboTeacherDept.SelectedIndex = -1;
                return;
            }
            txtTeacherId.Text = Convert.ToString(row["Id"]);
            txtTeacherName.Text = Convert.ToString(row["Name"]);
            cboTeacherDept.SelectedValue = Convert.ToString(row["DepartmentId"]);
        }

        private void btnTeacherAdd_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtTeacherName.Text)) { MessageBox.Show("Nhập tên giáo viên"); return; }
            if (cboTeacherDept.SelectedValue == null) { MessageBox.Show("Chọn khoa"); return; }
            string id = txtTeacherId.Text.Trim();
            if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã giáo viên chỉ gồm chữ số"); return; }
            if (SchoolData.Teachers.Rows.Find(id) != null) { MessageBox.Show("Mã giáo viên đã tồn tại"); return; }
            SchoolData.Teachers.Rows.Add(id, txtTeacherName.Text.Trim(), Convert.ToString(cboTeacherDept.SelectedValue));
            bsTeachers.ResetBindings(false);
            SelectRowById(gridTeachers, id);
        }

        private void btnTeacherUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsTeachers.Current as DataRowView;
            if (current == null) return;
            if (string.IsNullOrWhiteSpace(txtTeacherName.Text)) { MessageBox.Show("Nhập tên giáo viên"); return; }
            if (cboTeacherDept.SelectedValue == null) { MessageBox.Show("Chọn khoa"); return; }
            string newId = txtTeacherId.Text.Trim();
            string currentId = Convert.ToString(current["Id"]);
            if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã giáo viên chỉ gồm chữ số"); return; }
            if (newId != currentId)
            {
                if (SchoolData.Teachers.Rows.Find(newId) != null) { MessageBox.Show("Mã giáo viên đã tồn tại"); return; }
                // If teacher has courses, reassign TeacherId in those courses
                foreach (DataRow r in SchoolData.Courses.Rows)
                {
                    if (!r.IsNull("TeacherId") && Convert.ToString(r["TeacherId"]) == currentId)
                    {
                        r["TeacherId"] = newId;
                    }
                }
                current["Id"] = newId;
            }
            current["Name"] = txtTeacherName.Text.Trim();
            current["DepartmentId"] = Convert.ToString(cboTeacherDept.SelectedValue);
            bsTeachers.ResetCurrentItem();
        }

        private void btnTeacherDelete_Click(object sender, EventArgs e)
        {
            DataRowView current = bsTeachers.Current as DataRowView;
            if (current == null) return;
            // Prevent delete if teacher has courses
            string teacherId = Convert.ToString(current["Id"]);
            bool hasCourses = SchoolData.Courses.AsEnumerable().Any(r => !r.IsNull("TeacherId") && Convert.ToString(r["TeacherId"]) == teacherId);
            if (hasCourses)
            {
                MessageBox.Show("Không thể xóa: giáo viên đang dạy môn.");
                return;
            }
            if (MessageBox.Show("Xóa giáo viên này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes)
            {
                current.Delete();
            }
        }

        private void btnTeacherClear_Click(object sender, EventArgs e)
        {
            bsTeachers.Position = -1;
            RefreshTeacherInputs(null);
        }

        // Courses
        private void gridCourses_SelectionChanged(object sender, EventArgs e)
        {
            DataRowView current = bsCourses.Current as DataRowView;
            RefreshCourseInputs(current);
        }

        private void RefreshCourseInputs(DataRowView row)
        {
            if (row == null)
            {
                txtCourseId.Text = string.Empty;
                txtCourseName.Text = string.Empty;
                if (cboCourseTeacher.Items.Count > 0) cboCourseTeacher.SelectedIndex = -1;
                if (cboCourseRoom.Items.Count > 0) cboCourseRoom.SelectedIndex = -1;
                numCourseCredits.Value = 1;
                return;
            }
            txtCourseId.Text = Convert.ToString(row["Id"]);
            txtCourseName.Text = Convert.ToString(row["Name"]);
            object teacherIdObj = row["TeacherId"];
            if (teacherIdObj == DBNull.Value) cboCourseTeacher.SelectedIndex = -1; else cboCourseTeacher.SelectedValue = Convert.ToString(teacherIdObj);
            object roomIdObj = row["RoomId"];
            if (roomIdObj == DBNull.Value) cboCourseRoom.SelectedIndex = -1; else cboCourseRoom.SelectedValue = Convert.ToString(roomIdObj);
            numCourseCredits.Value = Convert.ToDecimal(row["Credits"]);
        }

        private void btnCourseAdd_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtCourseName.Text)) { MessageBox.Show("Nhập tên môn học"); return; }
            if (cboCourseTeacher.SelectedValue == null) { MessageBox.Show("Chọn giáo viên"); return; }
            if (cboCourseRoom.SelectedValue == null) { MessageBox.Show("Chọn phòng"); return; }
            string id = txtCourseId.Text.Trim();
            if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã môn học chỉ gồm chữ số"); return; }
            if (SchoolData.Courses.Rows.Find(id) != null) { MessageBox.Show("Mã môn học đã tồn tại"); return; }
            string teacherId = Convert.ToString(cboCourseTeacher.SelectedValue);
            int credits = Convert.ToInt32(numCourseCredits.Value);
            string roomId = Convert.ToString(cboCourseRoom.SelectedValue);
            SchoolData.Courses.Rows.Add(id, txtCourseName.Text.Trim(), teacherId, roomId, credits);
            bsCourses.ResetBindings(false);
            SelectRowById(gridCourses, id);
        }

        private void btnCourseUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsCourses.Current as DataRowView;
            if (current == null) return;
            if (string.IsNullOrWhiteSpace(txtCourseName.Text)) { MessageBox.Show("Nhập tên môn học"); return; }
            if (cboCourseTeacher.SelectedValue == null) { MessageBox.Show("Chọn giáo viên"); return; }
            if (cboCourseRoom.SelectedValue == null) { MessageBox.Show("Chọn phòng"); return; }
            string newId = txtCourseId.Text.Trim();
            string currentId = Convert.ToString(current["Id"]);
            if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã môn học chỉ gồm chữ số"); return; }
            if (newId != currentId)
            {
                if (SchoolData.Courses.Rows.Find(newId) != null) { MessageBox.Show("Mã môn học đã tồn tại"); return; }
                current["Id"] = newId;
            }
            current["Name"] = txtCourseName.Text.Trim();
            current["TeacherId"] = Convert.ToString(cboCourseTeacher.SelectedValue);
            current["RoomId"] = Convert.ToString(cboCourseRoom.SelectedValue);
            current["Credits"] = Convert.ToInt32(numCourseCredits.Value);
            bsCourses.ResetCurrentItem();
        }

        private void btnCourseDelete_Click(object sender, EventArgs e)
        {
            DataRowView current = bsCourses.Current as DataRowView;
            if (current == null) return;
            if (MessageBox.Show("Xóa môn học này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes)
            {
                current.Delete();
            }
        }

        private void btnCourseClear_Click(object sender, EventArgs e)
        {
            bsCourses.Position = -1;
            RefreshCourseInputs(null);
        }

        private void SelectRowById(DataGridView grid, string id)
        {
            foreach (DataGridViewRow row in grid.Rows)
            {
                if (row.DataBoundItem is DataRowView drv && Convert.ToString(drv["Id"]) == id)
                {
                    row.Selected = true;
                    grid.CurrentCell = row.Cells[0];
                    break;
                }
            }
        }

        private void btnSearch_Click(object sender, EventArgs e)
        {
            string s = (txtSearchStudent.Text ?? string.Empty).Trim().ToLower();
            string sId = (txtSearchStudentId.Text ?? string.Empty).Trim().ToLower();
            string c = (txtSearchCourse.Text ?? string.Empty).Trim().ToLower();
            string t = (txtSearchTeacher.Text ?? string.Empty).Trim().ToLower();

            var q = from enr in SchoolData.Enrollments.AsEnumerable()
                    join stu in SchoolData.Students.AsEnumerable() on Convert.ToString(enr["StudentId"]) equals Convert.ToString(stu["Id"]) into stuJoin
                    from stu in stuJoin.DefaultIfEmpty()
                    join crs in SchoolData.Courses.AsEnumerable() on Convert.ToString(enr["CourseId"]) equals Convert.ToString(crs["Id"]) into crsJoin
                    from crs in crsJoin.DefaultIfEmpty()
                    join tea in SchoolData.Teachers.AsEnumerable() on Convert.ToString(crs?["TeacherId"]) equals Convert.ToString(tea["Id"]) into teaJoin
                    from tea in teaJoin.DefaultIfEmpty()
                    join room in SchoolData.Rooms.AsEnumerable() on Convert.ToString(crs?["RoomId"]) equals Convert.ToString(room["Id"]) into roomJoin
                    from room in roomJoin.DefaultIfEmpty()
                    select new
                    {
                        StudentId = Convert.ToString(stu?["Id"]) ?? string.Empty,
                        StudentName = Convert.ToString(stu?["Name"]) ?? string.Empty,
                        CourseId = Convert.ToString(crs?["Id"]) ?? string.Empty,
                        CourseName = Convert.ToString(crs?["Name"]) ?? string.Empty,
                        TeacherId = Convert.ToString(tea?["Id"]) ?? string.Empty,
                        TeacherName = Convert.ToString(tea?["Name"]) ?? string.Empty,
                        RoomId = Convert.ToString(room?["Id"]) ?? string.Empty,
                        RoomName = Convert.ToString(room?["Name"]) ?? string.Empty,
                        EnrollDate = enr.Field<DateTime>("EnrollDate")
                    };

            if (!string.IsNullOrEmpty(s)) q = q.Where(x => x.StudentName.ToLower().Contains(s));
            if (!string.IsNullOrEmpty(sId)) q = q.Where(x => x.StudentId.ToLower().Contains(sId));
            if (!string.IsNullOrEmpty(c)) q = q.Where(x => x.CourseName.ToLower().Contains(c) || x.CourseId.ToLower().Contains(c));
            if (!string.IsNullOrEmpty(t)) q = q.Where(x => x.TeacherName.ToLower().Contains(t) || x.TeacherId.ToLower().Contains(t));

            gridSearch.DataSource = q.ToList();
            SetSearchGridHeaders();
        }

        private void btnSearchClear_Click(object sender, EventArgs e)
        {
            txtSearchStudent.Text = string.Empty;
            txtSearchStudentId.Text = string.Empty;
            txtSearchCourse.Text = string.Empty;
            txtSearchTeacher.Text = string.Empty;
            gridSearch.DataSource = null;
        }

        private void SetSearchGridHeaders()
        {
            if (gridSearch.Columns.Contains("StudentId")) gridSearch.Columns["StudentId"].HeaderText = "Mã SV";
            if (gridSearch.Columns.Contains("StudentName")) gridSearch.Columns["StudentName"].HeaderText = "Tên sinh viên";
            if (gridSearch.Columns.Contains("CourseId")) gridSearch.Columns["CourseId"].HeaderText = "Mã môn";
            if (gridSearch.Columns.Contains("CourseName")) gridSearch.Columns["CourseName"].HeaderText = "Tên môn";
            if (gridSearch.Columns.Contains("TeacherId")) gridSearch.Columns["TeacherId"].HeaderText = "Mã GV";
            if (gridSearch.Columns.Contains("TeacherName")) gridSearch.Columns["TeacherName"].HeaderText = "Tên giáo viên";
            if (gridSearch.Columns.Contains("RoomId")) gridSearch.Columns["RoomId"].HeaderText = "Mã phòng";
            if (gridSearch.Columns.Contains("RoomName")) gridSearch.Columns["RoomName"].HeaderText = "Tên phòng";
            if (gridSearch.Columns.Contains("EnrollDate")) gridSearch.Columns["EnrollDate"].HeaderText = "Ngày ĐK";
        }

        // Departments
        private void gridDepartments_SelectionChanged(object sender, EventArgs e)
        {
            DataRowView current = bsDepartments.Current as DataRowView;
            RefreshDepartmentInputs(current);
        }

        private void RefreshDepartmentInputs(DataRowView row)
        {
            if (row == null) { txtDepartmentId.Text = string.Empty; txtDepartmentName.Text = string.Empty; return; }
            txtDepartmentId.Text = Convert.ToString(row["Id"]);
            txtDepartmentName.Text = Convert.ToString(row["Name"]);
        }

        private void btnDepartmentAdd_Click(object sender, EventArgs e)
        {
            string id = txtDepartmentId.Text.Trim(); if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã khoa chỉ gồm chữ số"); return; }
            if (string.IsNullOrWhiteSpace(txtDepartmentName.Text)) { MessageBox.Show("Nhập tên khoa"); return; }
            if (SchoolData.Departments.Rows.Find(id) != null) { MessageBox.Show("Mã khoa đã tồn tại"); return; }
            SchoolData.Departments.Rows.Add(id, txtDepartmentName.Text.Trim());
            bsDepartments.ResetBindings(false); SelectRowById(gridDepartments, id);
        }

        private void btnDepartmentUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsDepartments.Current as DataRowView; if (current == null) return;
            string newId = txtDepartmentId.Text.Trim(); if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã khoa chỉ gồm chữ số"); return; }
            string curId = Convert.ToString(current["Id"]);
            if (newId != curId)
            {
                if (SchoolData.Departments.Rows.Find(newId) != null) { MessageBox.Show("Mã khoa đã tồn tại"); return; }
                foreach (DataRow r in SchoolData.Classes.Rows)
                { if (Convert.ToString(r["DepartmentId"]) == curId) r["DepartmentId"] = newId; }
                current["Id"] = newId;
            }
            current["Name"] = txtDepartmentName.Text.Trim(); bsDepartments.ResetCurrentItem();
        }

        private void btnDepartmentDelete_Click(object sender, EventArgs e)
        {
            DataRowView current = bsDepartments.Current as DataRowView; if (current == null) return;
            string depId = Convert.ToString(current["Id"]);
            bool hasClasses = SchoolData.Classes.AsEnumerable().Any(r => Convert.ToString(r["DepartmentId"]) == depId);
            if (hasClasses) { MessageBox.Show("Không thể xóa: còn lớp thuộc khoa này"); return; }
            if (MessageBox.Show("Xóa khoa này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes) current.Delete();
        }

        private void btnDepartmentClear_Click(object sender, EventArgs e)
        { bsDepartments.Position = -1; RefreshDepartmentInputs(null); }

        // Classes
        private void gridClasses_SelectionChanged(object sender, EventArgs e)
        { DataRowView current = bsClasses.Current as DataRowView; RefreshClassInputs(current); }

        private void RefreshClassInputs(DataRowView row)
        {
            if (row == null) { txtClassId.Text = string.Empty; txtClassName.Text = string.Empty; if (cboClassDepartment.Items.Count > 0) cboClassDepartment.SelectedIndex = -1; return; }
            txtClassId.Text = Convert.ToString(row["Id"]);
            txtClassName.Text = Convert.ToString(row["Name"]);
            cboClassDepartment.SelectedValue = Convert.ToString(row["DepartmentId"]);
        }

        private void btnClassAdd_Click(object sender, EventArgs e)
        {
            string id = txtClassId.Text.Trim(); if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã lớp chỉ gồm chữ số"); return; }
            if (string.IsNullOrWhiteSpace(txtClassName.Text)) { MessageBox.Show("Nhập tên lớp"); return; }
            if (cboClassDepartment.SelectedValue == null) { MessageBox.Show("Chọn khoa"); return; }
            if (SchoolData.Classes.Rows.Find(id) != null) { MessageBox.Show("Mã lớp đã tồn tại"); return; }
            SchoolData.Classes.Rows.Add(id, txtClassName.Text.Trim(), Convert.ToString(cboClassDepartment.SelectedValue));
            bsClasses.ResetBindings(false); SelectRowById(gridClasses, id);
        }

        private void btnClassUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsClasses.Current as DataRowView; if (current == null) return;
            string newId = txtClassId.Text.Trim(); if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã lớp chỉ gồm chữ số"); return; }
            string curId = Convert.ToString(current["Id"]);
            if (newId != curId)
            {
                if (SchoolData.Classes.Rows.Find(newId) != null) { MessageBox.Show("Mã lớp đã tồn tại"); return; }
                current["Id"] = newId;
            }
            current["Name"] = txtClassName.Text.Trim();
            current["DepartmentId"] = Convert.ToString(cboClassDepartment.SelectedValue);
            bsClasses.ResetCurrentItem();
        }

        private void btnClassDelete_Click(object sender, EventArgs e)
        { DataRowView current = bsClasses.Current as DataRowView; if (current == null) return; if (MessageBox.Show("Xóa lớp này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes) current.Delete(); }

        private void btnClassClear_Click(object sender, EventArgs e)
        { bsClasses.Position = -1; RefreshClassInputs(null); }

        // Rooms
        private void gridRooms_SelectionChanged(object sender, EventArgs e)
        { DataRowView current = bsRooms.Current as DataRowView; RefreshRoomInputs(current); }

        private void RefreshRoomInputs(DataRowView row)
        {
            if (row == null) { txtRoomId.Text = string.Empty; txtRoomName.Text = string.Empty; numRoomCapacity.Value = 1; return; }
            txtRoomId.Text = Convert.ToString(row["Id"]);
            txtRoomName.Text = Convert.ToString(row["Name"]);
            numRoomCapacity.Value = Convert.ToDecimal(row["Capacity"]);
        }

        private void btnRoomAdd_Click(object sender, EventArgs e)
        {
            string id = txtRoomId.Text.Trim(); if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã phòng chỉ gồm chữ số"); return; }
            if (string.IsNullOrWhiteSpace(txtRoomName.Text)) { MessageBox.Show("Nhập tên phòng"); return; }
            if (SchoolData.Rooms.Rows.Find(id) != null) { MessageBox.Show("Mã phòng đã tồn tại"); return; }
            SchoolData.Rooms.Rows.Add(id, txtRoomName.Text.Trim(), Convert.ToInt32(numRoomCapacity.Value));
            bsRooms.ResetBindings(false); SelectRowById(gridRooms, id);
        }

        private void btnRoomUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsRooms.Current as DataRowView; if (current == null) return;
            string newId = txtRoomId.Text.Trim(); if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã phòng chỉ gồm chữ số"); return; }
            string curId = Convert.ToString(current["Id"]);
            if (newId != curId)
            {
                if (SchoolData.Rooms.Rows.Find(newId) != null) { MessageBox.Show("Mã phòng đã tồn tại"); return; }
                current["Id"] = newId;
            }
            current["Name"] = txtRoomName.Text.Trim();
            current["Capacity"] = Convert.ToInt32(numRoomCapacity.Value);
            bsRooms.ResetCurrentItem();
        }

        private void btnRoomDelete_Click(object sender, EventArgs e)
        { DataRowView current = bsRooms.Current as DataRowView; if (current == null) return; if (MessageBox.Show("Xóa phòng này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes) current.Delete(); }

        private void btnRoomClear_Click(object sender, EventArgs e)
        { bsRooms.Position = -1; RefreshRoomInputs(null); }

        // Enrollments
        private void gridEnrollments_SelectionChanged(object sender, EventArgs e)
        { DataRowView current = bsEnrollments.Current as DataRowView; RefreshEnrollmentInputs(current); }

        private void RefreshEnrollmentInputs(DataRowView row)
        {
            if (row == null) { txtEnrollmentId.Text = string.Empty; if (cboEnrollmentStudent.Items.Count > 0) cboEnrollmentStudent.SelectedIndex = -1; if (cboEnrollmentCourse.Items.Count > 0) cboEnrollmentCourse.SelectedIndex = -1; dtpEnrollmentDate.Value = DateTime.Today; return; }
            txtEnrollmentId.Text = Convert.ToString(row["Id"]);
            cboEnrollmentStudent.SelectedValue = Convert.ToString(row["StudentId"]);
            cboEnrollmentCourse.SelectedValue = Convert.ToString(row["CourseId"]);
            dtpEnrollmentDate.Value = Convert.ToDateTime(row["EnrollDate"]);
        }

        private void btnEnrollmentAdd_Click(object sender, EventArgs e)
        {
            string id = txtEnrollmentId.Text.Trim(); if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã đăng ký chỉ gồm chữ số"); return; }
            if (cboEnrollmentStudent.SelectedValue == null) { MessageBox.Show("Chọn sinh viên"); return; }
            if (cboEnrollmentCourse.SelectedValue == null) { MessageBox.Show("Chọn môn học"); return; }
            if (SchoolData.Enrollments.Rows.Find(id) != null) { MessageBox.Show("Mã đăng ký đã tồn tại"); return; }
            SchoolData.Enrollments.Rows.Add(id, Convert.ToString(cboEnrollmentStudent.SelectedValue), Convert.ToString(cboEnrollmentCourse.SelectedValue), dtpEnrollmentDate.Value.Date);
            bsEnrollments.ResetBindings(false); SelectRowById(gridEnrollments, id);
        }

        private void btnEnrollmentUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsEnrollments.Current as DataRowView; if (current == null) return;
            string newId = txtEnrollmentId.Text.Trim(); if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã đăng ký chỉ gồm chữ số"); return; }
            string curId = Convert.ToString(current["Id"]);
            if (newId != curId)
            {
                if (SchoolData.Enrollments.Rows.Find(newId) != null) { MessageBox.Show("Mã đăng ký đã tồn tại"); return; }
                foreach (DataRow r in SchoolData.Grades.Rows)
                { if (Convert.ToString(r["EnrollmentId"]) == curId) r["EnrollmentId"] = newId; }
                current["Id"] = newId;
            }
            current["StudentId"] = Convert.ToString(cboEnrollmentStudent.SelectedValue);
            current["CourseId"] = Convert.ToString(cboEnrollmentCourse.SelectedValue);
            current["EnrollDate"] = dtpEnrollmentDate.Value.Date;
            bsEnrollments.ResetCurrentItem();
        }

        private void btnEnrollmentDelete_Click(object sender, EventArgs e)
        {
            DataRowView current = bsEnrollments.Current as DataRowView; if (current == null) return;
            string enrId = Convert.ToString(current["Id"]);
            bool hasGrade = SchoolData.Grades.AsEnumerable().Any(r => Convert.ToString(r["EnrollmentId"]) == enrId);
            if (hasGrade) { MessageBox.Show("Không thể xóa: đã có điểm cho đăng ký này"); return; }
            if (MessageBox.Show("Xóa đăng ký này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes) current.Delete();
        }

        private void btnEnrollmentClear_Click(object sender, EventArgs e)
        { bsEnrollments.Position = -1; RefreshEnrollmentInputs(null); }

        // Grades
        private void gridGrades_SelectionChanged(object sender, EventArgs e)
        { DataRowView current = bsGrades.Current as DataRowView; RefreshGradeInputs(current); }

        private void RefreshGradeInputs(DataRowView row)
        {
            if (row == null) { txtGradeId.Text = string.Empty; if (cboGradeEnrollment.Items.Count > 0) cboGradeEnrollment.SelectedIndex = -1; numGradeScore.Value = 0; return; }
            txtGradeId.Text = Convert.ToString(row["Id"]);
            cboGradeEnrollment.SelectedValue = Convert.ToString(row["EnrollmentId"]);
            numGradeScore.Value = Convert.ToDecimal(row["Score"]);
        }

        private void btnGradeAdd_Click(object sender, EventArgs e)
        {
            string id = txtGradeId.Text.Trim(); if (string.IsNullOrEmpty(id) || !id.All(char.IsDigit)) { MessageBox.Show("Mã điểm chỉ gồm chữ số"); return; }
            if (cboGradeEnrollment.SelectedValue == null) { MessageBox.Show("Chọn đăng ký"); return; }
            if (SchoolData.Grades.Rows.Find(id) != null) { MessageBox.Show("Mã điểm đã tồn tại"); return; }
            SchoolData.Grades.Rows.Add(id, Convert.ToString(cboGradeEnrollment.SelectedValue), Convert.ToInt32(numGradeScore.Value));
            bsGrades.ResetBindings(false); SelectRowById(gridGrades, id);
        }

        private void btnGradeUpdate_Click(object sender, EventArgs e)
        {
            DataRowView current = bsGrades.Current as DataRowView; if (current == null) return;
            string newId = txtGradeId.Text.Trim(); if (string.IsNullOrEmpty(newId) || !newId.All(char.IsDigit)) { MessageBox.Show("Mã điểm chỉ gồm chữ số"); return; }
            string curId = Convert.ToString(current["Id"]);
            if (newId != curId)
            {
                if (SchoolData.Grades.Rows.Find(newId) != null) { MessageBox.Show("Mã điểm đã tồn tại"); return; }
                current["Id"] = newId;
            }
            current["EnrollmentId"] = Convert.ToString(cboGradeEnrollment.SelectedValue);
            current["Score"] = Convert.ToInt32(numGradeScore.Value);
            bsGrades.ResetCurrentItem();
        }

        private void btnGradeDelete_Click(object sender, EventArgs e)
        { DataRowView current = bsGrades.Current as DataRowView; if (current == null) return; if (MessageBox.Show("Xóa điểm này?", "Xác nhận", MessageBoxButtons.YesNo) == DialogResult.Yes) current.Delete(); }

        private void btnGradeClear_Click(object sender, EventArgs e)
        { bsGrades.Position = -1; RefreshGradeInputs(null); }
    }
}