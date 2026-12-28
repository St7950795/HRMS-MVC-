using System;
using System.Collections.Generic;

namespace HRMS_MVC__main_.Models
{
    public class EmployeeTimesheetModel
    {
        public int TimesheetId { get; set; }
        public int UserId { get; set; }
        public int ProjectId { get; set; }
        public string EmployeeName { get; set; } = "";
        public string ProjectName { get; set; } = "";
        public DateTime CreatedAt { get; set; }
        public decimal WorkHours { get; set; }
        public string Status { get; set; } = "Draft";
        public int TotalRecords { get; set; }
    }

    public class TimesheetProjectModel
    {
        public int ProjectId { get; set; }
        public string ProjectName { get; set; } = "";
    }

    public class EmployeeTimesheetPageViewModel
    {
        public List<EmployeeTimesheetModel> Timesheets { get; set; } = new();
        public List<TimesheetProjectModel> Projects { get; set; } = new();
        public string SelectedPeriod { get; set; } = "All";
        public string SearchProject { get; set; } = "";
        public string SortOrder { get; set; } = "";
        public string DefaultWorkDate { get; set; } = "";
        public string? Message { get; set; }
        public string MessageType { get; set; } = "alert-success";
    }
}