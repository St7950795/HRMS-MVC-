using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminGeneratePayslipService
    {
        List<PayslipEmployeeOptionModel> GetEmployeesForPayslip();
        List<GeneratedPayslipDetailModel> GetGeneratedPayslips(int? userId, string month, int year);
        string GeneratePayslips(int? userId, string month, int year);
    }
}