#nullable disable
using System;
using System.Collections.Generic;

using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Models
{
    public class Dashboard
    {
        public Account Account { get; set; }
        public Profile Profile { get; set; }
        public List<Profile> People { get; set; }
        public List<AttendanceRow> Attendance { get; set; }
        public List<LeaveRow> Leaves { get; set; }
        public List<LeaveType> LeaveTypes { get; set; }
        public List<ProjectRow> Projects { get; set; }
        public List<TaskRow> Tasks { get; set; }
        public int TotalLeave { get; set; }
        public int UsedLeave { get; set; }
        public AdminDashboardSummary AdminSummary { get; set; }
        public int Year { get; set; }
    }

    public class AdminDashboardSummary
    {
        public int AttendanceRecords { get; set; }
        public int Present { get; set; }
        public int Absent { get; set; }
        public decimal ProductionHours { get; set; }
        public decimal OvertimeHours { get; set; }
        public decimal BreakHours { get; set; }
        public decimal WorkingHours { get; set; }
        public int Projects { get; set; }
        public int Clients { get; set; }
        public int Tasks { get; set; }
        public int Completed { get; set; }
        public int OnHold { get; set; }
        public int InProgress { get; set; }
        public int Pending { get; set; }
        public int NewHires { get; set; }
        public List<AdminDashboardItem> Items { get; set; }
    }

    public class AdminDashboardItem
    {
        public string Category { get; set; }
        public string Title { get; set; }
        public DateTime Date { get; set; }
    }

    public class DepartmentRow
    {
        public string Name { get; set; }
        public string Status { get; set; }
    }

    public class Profile
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string Email { get; set; }
        public string Phone { get; set; }
        public string Department { get; set; }
        public string Designation { get; set; }
        public DateTime Joined { get; set; }
        public string Picture { get; set; }
    }

    public class AttendanceRow
    {
        public string Name { get; set; }
        public DateTime Date { get; set; }
        public DateTime? CheckIn { get; set; }
        public DateTime? CheckOut { get; set; }
        public decimal Hours { get; set; }
        public string Status { get; set; }
    }

    public class LeaveRow
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string Name { get; set; }
        public string Type { get; set; }
        public DateTime Start { get; set; }
        public DateTime End { get; set; }
        public int Days { get; set; }
        public string Status { get; set; }
    }

    public class LeaveType
    {
        public int Id { get; set; }
        public string Name { get; set; }
    }

    public class ProjectRow
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string Manager { get; set; }
        public DateTime Deadline { get; set; }
        public string Status { get; set; }
        public string Picture { get; set; }
    }

    public class TaskRow
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string Project { get; set; }
        public DateTime Deadline { get; set; }
        public string Status { get; set; }
    }
}
