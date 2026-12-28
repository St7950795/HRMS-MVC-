using System;
using System.Collections.Generic;

namespace HRMS_MVC__main_.Models
{
    public class EmployeeAttendanceModel
    {
        public int AttendanceId { get; set; }
        public int UserId { get; set; }
        public DateTime Date { get; set; }
        public DateTime? CheckIn { get; set; }
        public DateTime? CheckOut { get; set; }
        public string Status { get; set; } = "Absent";
        public decimal WorkingHours { get; set; }
        public decimal BreakHours { get; set; }
        public int Late { get; set; }
        public decimal ProductionHours { get; set; }
        public int TotalRecords { get; set; }
    }

    public class EmployeeAttendanceSummaryModel
    {
        public string EmployeeName { get; set; } = "Employee";
        public decimal TodayProductionHours { get; set; }
        public decimal TargetDailyHours { get; set; } = 9m;
        public decimal WeekHours { get; set; }
        public decimal TargetWeeklyHours { get; set; } = 40m;
        public decimal MonthHours { get; set; }
        public decimal TargetMonthlyHours { get; set; } = 160m;
        public decimal MonthOvertimeHours { get; set; }
        public decimal TargetOvertimeHours { get; set; } = 28m;
        public decimal TotalWorkingHours { get; set; }
        public decimal BreakHours { get; set; }
        public decimal OvertimeHours { get; set; }
        public DateTime? CheckInTime { get; set; }
        public DateTime? CheckOutTime { get; set; }
        public DateTime? LunchInTime { get; set; }
        public DateTime? LunchOutTime { get; set; }
        public bool IsCheckedIn => CheckInTime.HasValue && !CheckOutTime.HasValue;
        public bool IsAtLunch => LunchInTime.HasValue && !LunchOutTime.HasValue;
        public string TodayStatus { get; set; } = "Not Checked In";
    }

    public class EmployeeAttendancePageViewModel
    {
        public EmployeeAttendanceSummaryModel Summary { get; set; } = new();
        public List<EmployeeAttendanceModel> History { get; set; } = new();
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string StatusFilter { get; set; } = "All";
        public string SortOrder { get; set; } = "DESC";
        public string CurrentDateTimeText { get; set; } = "";
        public string CurrentDateText { get; set; } = "";
        public string? Message { get; set; }
        public string MessageType { get; set; } = "alert-success";
    }
}