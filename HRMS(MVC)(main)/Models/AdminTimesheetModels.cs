using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class AdminTimesheetModel
    {
        public int TimesheetId { get; set; }
        public int UserId { get; set; }
        public string EmployeeName { get; set; } = "";
        public string EmployeeImage { get; set; } = "/assets/img/profiles/avatar-01.jpg";
        public DateTime CreatedAt { get; set; }
        public string ProjectName { get; set; } = "";
        public decimal WorkHours { get; set; }
        public string Status { get; set; } = "Pending Approval";
        public int ProjectId { get; set; }
        public int TotalRecords { get; set; }
    }

    public class AdminTimesheetProjectModel
    {
        public int ProjectId { get; set; }
        public string ProjectName { get; set; } = "";
    }

    public class AdminTimesheetPageViewModel
    {
        public string? Message { get; set; }
        public List<string> Projects { get; set; } = new();
        public List<AdminTimesheetModel> Timesheets { get; set; } = new();
    }
}