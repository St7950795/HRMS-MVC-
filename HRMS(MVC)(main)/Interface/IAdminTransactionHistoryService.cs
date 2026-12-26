using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminTransactionHistoryService
    {
        List<PayslipTransactionItemModel> GetPayslipTransactions(string? month, int? year, string? department, string? designation);
        List<string> GetDistinctDepartments();
        List<string> GetDistinctDesignations();
        string DeletePayslipTransaction(int payslipId);
    }
}