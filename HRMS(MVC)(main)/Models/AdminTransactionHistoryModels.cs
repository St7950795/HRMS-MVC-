using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class PayslipTransactionItemModel
    {
        public int PayslipId { get; set; }
        public int UserId { get; set; }
        public string EmployeeName { get; set; } = "";
        public string DesignationName { get; set; } = "";
        public string ProfilePicture { get; set; } = "/assets/img/profiles/avatar-01.jpg";
        public string Email { get; set; } = "";
        public string PhoneNumber { get; set; } = "";
        public string DepartmentName { get; set; } = "";
        public DateTime GeneratedDate { get; set; }
        public string Month { get; set; } = "";
        public int Year { get; set; }
        public string MonthYearDisplay { get; set; } = "";
        public decimal TotalSalary { get; set; }
        public decimal NetSalary { get; set; }
        public string PayslipPath { get; set; } = "";
    }

    public class AdminTransactionHistoryPageViewModel
    {
        public string? Message { get; set; }
        public List<string> Departments { get; set; } = new();
        public List<string> Designations { get; set; } = new();
        public List<PayslipTransactionItemModel> Transactions { get; set; } = new();
    }
}