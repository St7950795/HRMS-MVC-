using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class ManagerLeaveItemModel
    {
        public int LeaveRequestId { get; set; }
        public int LeaveTypeId { get; set; }
        public int UserId { get; set; }
        public string LeaveType { get; set; } = "";
        public string EmployeeName { get; set; } = "";
        public string ApprovedBy { get; set; } = "";
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Reason { get; set; } = "";
        public int NumberOfDays { get; set; }
        public string Status { get; set; } = "Pending";
    }

    public class ManagerLeaveTypeModel
    {
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
    }

    public class ManagerLeavePageViewModel
    {
        public int? SelectedLeaveTypeId { get; set; }
        public string? Message { get; set; }
        public List<ManagerLeaveTypeModel> LeaveTypes { get; set; } = new();
        public List<ManagerLeaveItemModel> LeaveRequests { get; set; } = new();
    }
    public class LeaveAllocationItemModel
    {
        public int DepartmentLeavesId { get; set; }
        public int DepartmentId { get; set; }
        public string DepartmentName { get; set; } = "";
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public int LeavesCount { get; set; }
        public string Status { get; set; } = "Active";
    }

    public class LeaveAllocationPageViewModel
    {
        public string? Message { get; set; }
        public List<LeaveAllocationItemModel> Items { get; set; } = new();
    }
}