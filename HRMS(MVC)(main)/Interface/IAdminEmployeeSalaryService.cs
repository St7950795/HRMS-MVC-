using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminEmployeeSalaryService
    {
        List<PayrollEmployeeDropdownModel> GetEmployees();
        List<SalaryEarningItemModel> GetMasterEarningsPreview();
        List<SalaryDeductionItemModel> GetMasterDeductionsPreview();
        EmployeeSalaryCalculationResultModel GetEmployeeSalaryBreakdown(int userId, decimal totalSalary);
        string AddEmployeeSalary(int userId, decimal totalSalary);
    }
}