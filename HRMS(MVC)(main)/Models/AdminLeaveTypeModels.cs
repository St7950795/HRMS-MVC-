using System.Collections.Generic;

namespace HRMS.Models
{
    public class AdminLeaveTypeModel
    {
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public string Status { get; set; } = "Active";
    }

    public class AdminLeaveTypePageViewModel
    {
        public string? Message { get; set; }
        public List<AdminLeaveTypeModel> LeaveTypes { get; set; } = new();
    }
}