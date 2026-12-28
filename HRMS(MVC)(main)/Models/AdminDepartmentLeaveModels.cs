using System.Collections.Generic;

namespace HRMS.Models
{
    public class AdminDepartmentLeaveModel
    {
        public int DepartmentLeavesId { get; set; }
        public int DepartmentId { get; set; }
        public string DepartmentName { get; set; } = "";
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public int LeavesCount { get; set; }
        public string Status { get; set; } = "Active";
    }

    public class AdminDepartmentLeavePageViewModel
    {
        public string? Message { get; set; }
        public List<AdminDepartmentLeaveModel> DepartmentLeaves { get; set; } = new();
    }
}