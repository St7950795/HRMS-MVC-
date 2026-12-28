using System;
using System.Collections.Generic;

namespace HRMS_MVC__main_.Models
{
    public class ManagerTimesheetModel
    {
        public int TimesheetId { get; set; }
        public int UserId { get; set; }
        public string EmployeeName { get; set; } = "";
        public DateTime CreatedAt { get; set; }
        public string ProjectName { get; set; } = "";
        public decimal WorkHours { get; set; }
        public string Status { get; set; } = "Pending";
        public int ProjectId { get; set; }
        public int TotalRecords { get; set; }
    }

    public class ManagerProjectModel
    {
        public int ProjectId { get; set; }
        public string ProjectName { get; set; } = "";
    }

    public class ManagerTimesheetPageViewModel
    {
        public string? Message { get; set; }
        public string MessageType { get; set; } = "alert-info";
        public List<ManagerTimesheetModel> Timesheets { get; set; } = new();
        public List<ManagerProjectModel> Projects { get; set; } = new();
    }
}