using System.Collections.Generic;

namespace HRMS.Models
{
    public class AdminLeaveSettingModel
    {
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public string Status { get; set; } = "Active";
    }

    public class LeaveSettingDepartmentModel
    {
        public int DepartmentId { get; set; }
        public string Name { get; set; } = "";
    }

    public class AdminLeaveSettingPageViewModel
    {
        public string? SuccessMessage { get; set; }
        public string? ErrorMessage { get; set; }
        public List<AdminLeaveSettingModel> LeaveSettings { get; set; } = new();
        public List<LeaveSettingDepartmentModel> Departments { get; set; } = new();
    }
}