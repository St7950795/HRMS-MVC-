using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class PayslipEmployeeOptionModel
    {
        public int UserId { get; set; }
        public string EmployeeName { get; set; } = "";
    }

    public class GeneratedPayslipDetailModel
    {
        public int PayslipId { get; set; }
        public int UserId { get; set; }
        public string EmployeeName { get; set; } = "";
        public string Month { get; set; } = "";
        public int Year { get; set; }
        public DateTime? GeneratedOn { get; set; }
        public string DepartmentName { get; set; } = "";
        public string DesignationName { get; set; } = "";
        public string Email { get; set; } = "";
        public decimal TotalSalary { get; set; }
        public decimal NetSalary { get; set; }
        public string Earnings { get; set; } = "";
        public decimal TotalEarnings { get; set; }
        public string Deductions { get; set; } = "";
        public decimal TotalDeductions { get; set; }
    }

    public class AdminGeneratePayslipsPageViewModel
    {
        public string SelectedEmployee { get; set; } = "";
        public string SelectedMonth { get; set; } = "";
        public string YearInput { get; set; } = DateTime.Today.Year.ToString();
        public string? Message { get; set; }
        public bool ShowGeneratedPayslips { get; set; }
        public List<PayslipEmployeeOptionModel> Employees { get; set; } = new();
        public List<GeneratedPayslipDetailModel> GeneratedPayslips { get; set; } = new();
    }
}