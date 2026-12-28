using System.Collections.Generic;

namespace HRMS.Models
{
    public class DepartmentDropdownModel
    {
        public int DepartmentId { get; set; }
        public string Name { get; set; } = "";
    }

    public class LeaveTypeDropdownModel
    {
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
    }

    public class AdminAllocateLeaveModel
    {
        public int DepartmentId { get; set; }
        public int LeaveTypeId { get; set; }
        public int LeavesCount { get; set; }
    }

    public class AdminAllocateLeavePageViewModel
    {
        public int? DepartmentId { get; set; }
        public int? LeaveTypeId { get; set; }
        public int? LeavesCount { get; set; }
        public string? SuccessMessage { get; set; }
        public string? ErrorMessage { get; set; }
        public List<DepartmentDropdownModel> Departments { get; set; } = new();
        public List<LeaveTypeDropdownModel> LeaveTypes { get; set; } = new();
    }
}