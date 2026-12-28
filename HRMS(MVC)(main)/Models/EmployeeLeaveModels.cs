using System;
using System.Collections.Generic;

namespace HRMS_MVC__main_.Models
{
    public class EmployeeLeaveModel
    {
        public int LeaveRequestId { get; set; }
        public int UserId { get; set; }
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public string Reason { get; set; } = "";
        public string Status { get; set; } = "Pending";
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public int NumberOfDays { get; set; }
    }

    public class EmployeeLeaveSummaryModel
    {
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
        public int TotalLeaves { get; set; }
        public int UsedLeaves { get; set; }
        public int RemainingLeaves { get; set; }
    }

    public class EmployeeLeaveTypeModel
    {
        public int LeaveTypeId { get; set; }
        public string LeaveType { get; set; } = "";
    }

    public class EmployeeApplyLeaveModel
    {
        public int UserId { get; set; }
        public int? LeaveTypeId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string Reason { get; set; } = "";
    }

    public class EmployeeLeavePageViewModel
    {
        public string? PageMessage { get; set; }
        public string? ModalError { get; set; }
        public bool ShowModal { get; set; }
        public EmployeeApplyLeaveModel ApplyForm { get; set; } = new();
        public List<EmployeeLeaveSummaryModel> LeaveSummaries { get; set; } = new();
        public List<EmployeeLeaveModel> LeaveRequests { get; set; } = new();
        public List<EmployeeLeaveTypeModel> LeaveTypes { get; set; } = new();
    }
}