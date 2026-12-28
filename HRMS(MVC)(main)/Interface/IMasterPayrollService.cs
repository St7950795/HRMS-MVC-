using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IMasterPayrollService
    {
        // Dropdowns
        List<PayrollDeptItemModel> GetDepartments();
        List<PayrollDesigItemModel> GetDesignationsByDepartment(int departmentId);
        List<PayrollDesigItemModel> GetAllDesignations();

        // Earning Type
        List<MasterEarningTypeModel> GetEarningTypes();
        string AddEarningType(string earningName);
        string UpdateEarningType(int earningTypeId, string earningName);
        string DeleteEarningType(int earningTypeId);

        // Earning Rules
        List<MasterEarningRuleModel> GetEarnings();
        string AddEarning(int earntypeId, decimal percentage, int departmentId, int designationId, string createdBy);
        string UpdateEarning(int earningsId, int earntypeId, decimal percentage, int departmentId, int designationId, string modifiedBy);
        string DeleteEarning(int earningsId);

        // Deduction Type
        List<MasterDeductionTypeModel> GetDeductionTypes();
        string AddDeductionType(string deductionName);
        string UpdateDeductionType(int deductionTypeId, string deductionsName);
        string DeleteDeductionType(int deductionTypeId);

        // Deduction Rules
        List<MasterDeductionRuleModel> GetDeductions();
        string AddDeduction(int deductionTypeId, decimal percentage, int departmentId, int designationId, string createdBy);
        string UpdateDeduction(int deductionId, int deductionTypeId, decimal percentage, int departmentId, int designationId, string modifiedBy);
        string DeleteDeduction(int deductionId);
    }
}