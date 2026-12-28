using System.Collections.Generic;

namespace HRMS.Models
{
    public class PayrollEmployeeDropdownModel
    {
        public int UserId { get; set; }
        public string EmployeeName { get; set; } = "";
        public string DepartmentName { get; set; } = "";
        public string DesignationName { get; set; } = "";
    }

    public class SalaryEarningItemModel
    {
        public int EarningId { get; set; }
        public string EarningName { get; set; } = "";
        public decimal EarningsPercentage { get; set; }
        public decimal EarningAmount { get; set; }
    }

    public class SalaryDeductionItemModel
    {
        public int DeductionId { get; set; }
        public string DeductionsName { get; set; } = "";
        public decimal DeductionPercentage { get; set; }
        public decimal DeductionAmount { get; set; }
    }

    public class EmployeeSalaryCalculationResultModel
    {
        public List<SalaryEarningItemModel> Earnings { get; set; } = new();
        public List<SalaryDeductionItemModel> Deductions { get; set; } = new();
        public decimal TotalSalary { get; set; }
        public decimal TotalEarnings { get; set; }
        public decimal TotalDeductions { get; set; }
        public decimal NetSalary { get; set; }
        public string? Message { get; set; }
    }

    public class AdminEmployeeSalaryPageViewModel
    {
        public int? SelectedUserId { get; set; }
        public string? TotalSalaryInput { get; set; }
        public string? SuccessMessage { get; set; }
        public string? ErrorMessage { get; set; }
        public List<PayrollEmployeeDropdownModel> Employees { get; set; } = new();
        public List<SalaryEarningItemModel> Earnings { get; set; } = new();
        public List<SalaryDeductionItemModel> Deductions { get; set; } = new();
    }
}