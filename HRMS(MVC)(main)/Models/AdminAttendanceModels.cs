using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class AdminAttendanceModel
    {
        public int AttendanceId { get; set; }
        public int UserId { get; set; }
        public DateTime Date { get; set; }
        public string EmployeeName { get; set; } = "";
        public string DepartmentName { get; set; } = "";
        public string ProfilePicture { get; set; } = "/assets/img/profiles/avatar-01.jpg";
        public string Status { get; set; } = "Absent";
        public DateTime? CheckIn { get; set; }
        public DateTime? CheckOut { get; set; }
        public decimal BreakHours { get; set; }
        public int Late { get; set; }
        public decimal ProductionHours { get; set; }
    }

    public class AdminAttendanceDashboardModel
    {
        public int TotalRecords { get; set; }
        public int PresentDays { get; set; }
        public int AbsentDays { get; set; }
        public int HalfDays { get; set; }
        public int LateCount { get; set; }
    }

    public class AttendanceDepartmentModel
    {
        public int DepartmentId { get; set; }
        public string Name { get; set; } = "";
    }

    public class AdminAttendancePageViewModel
    {
        public string? Message { get; set; }
        public AdminAttendanceDashboardModel Summary { get; set; } = new();
        public List<AttendanceDepartmentModel> Departments { get; set; } = new();
        public List<AdminAttendanceModel> AttendanceList { get; set; } = new();
        public List<AdminAttendanceModel> TodayAbsentees { get; set; } = new();
    }
}