using System;
using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminEmployeeSalaryListService
    {
        List<EmployeeSalaryListItemModel> GetEmployeeSalaries(DateTime? startDate, DateTime? endDate, string? search);
        string DeleteEmployeeSalary(int salaryId);
        string GeneratePayslipForUser(int userId, string month, int year, string payslipPath);
    }
}