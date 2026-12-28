using System.Collections.Generic;

namespace HRMS_MVC__main_.Models
{
    public class EmployeeDepartmentLeaveModel
    {
        public int DepartmentLeavesId { get; set; }
        public int DepartmentId { get; set; }
        public string DepartmentName { get; set; } = "";
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public int LeavesCount { get; set; }
        public string Status { get; set; } = "Active";
    }

    public class EmployeeDepartmentLeavePageViewModel
    {
        public string? Message { get; set; }
        public bool IsSuccess { get; set; }
        public List<EmployeeDepartmentLeaveModel> Items { get; set; } = new();
    }
}