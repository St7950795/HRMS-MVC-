using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class MasterEarningTypeModel
    {
        public int EarntypeId { get; set; }
        public string EarningName { get; set; } = "";
    }

    public class MasterEarningRuleModel
    {
        public int EarningsId { get; set; }
        public int EarntypeId { get; set; }
        public string EarningName { get; set; } = "";
        public decimal EarningsPercentage { get; set; }
        public int DepartmentId { get; set; }
        public string DepartmentName { get; set; } = "";
        public int DesignationId { get; set; }
        public string DesignationName { get; set; } = "";
        public DateTime? CreatedAt { get; set; }
    }

    public class MasterDeductionTypeModel
    {
        public int DeductionTypeId { get; set; }
        public string DeductionsName { get; set; } = "";
    }

    public class MasterDeductionRuleModel
    {
        public int DeductionId { get; set; }
        public int DeductionTypeId { get; set; }
        public string DeductionsName { get; set; } = "";
        public decimal DeductionPercentage { get; set; }
        public int DepartmentId { get; set; }
        public string DepartmentName { get; set; } = "";
        public int DesignationId { get; set; }
        public string DesignationName { get; set; } = "";
        public DateTime? CreatedAt { get; set; }
    }

    public class PayrollDeptItemModel
    {
        public int DepartmentId { get; set; }
        public string Name { get; set; } = "";
    }

    public class PayrollDesigItemModel
    {
        public int DesignationId { get; set; }
        public int DepartmentId { get; set; }
        public string Name { get; set; } = "";
    }

    public class MasterPayrollRuleTypeOptionModel
    {
        public int Id { get; set; }
        public string Name { get; set; } = "";
    }

    public class MasterPayrollRowItem
    {
        public int Id { get; set; }
        public int TypeId { get; set; }
        public string Name { get; set; } = "";
        public string PercentageText { get; set; } = "";
        public int DepartmentId { get; set; }
        public string DepartmentName { get; set; } = "";
        public int DesignationId { get; set; }
        public string DesignationName { get; set; } = "";
    }

    public class AdminMasterPayrollPageViewModel
    {
        public string CurrentMode { get; set; } = "EarningType";
        public string? Message { get; set; }
        public bool IsEarningSection => CurrentMode == "EarningType" || CurrentMode == "Earning";
        public bool IsRuleMode => CurrentMode == "Earning" || CurrentMode == "Deduction";

        public string TopAddText { get; set; } = "Add Earning Type";
        public string TypeColHeader { get; set; } = "Earning Type Name";
        public string RuleNameHeader { get; set; } = "Earning";
        public string RulePctHeader { get; set; } = "Earning Percentage";

        public string AddTypeModalTitle { get; set; } = "Add Earning Type";
        public string AddTypeFieldLabel { get; set; } = "Earning Name";
        public string AddTypeSubmitText { get; set; } = "Add Earning Type";

        public string EditTypeModalTitle { get; set; } = "Edit Earning Type";
        public string EditTypeFieldLabel { get; set; } = "Earning Name";
        public string EditTypeSubmitText { get; set; } = "Save Changes";

        public string AddRuleModalTitle { get; set; } = "Add Earning";
        public string AddRuleNameLabel { get; set; } = "Earning Name";
        public string AddRulePctLabel { get; set; } = "Earning Percentage";
        public string AddRuleSubmitText { get; set; } = "Add Earning";
        public string RuleTypePlaceholder { get; set; } = "Select an Earning";

        public string EditRuleModalTitle { get; set; } = "Edit Earning";
        public string EditRuleNameLabel { get; set; } = "Earning Name";
        public string EditRulePctLabel { get; set; } = "Earning Percentage";
        public string EditRuleSubmitText { get; set; } = "Save Changes";

        public List<MasterPayrollRowItem> Rows { get; set; } = new();
        public List<MasterPayrollRuleTypeOptionModel> RuleTypeOptions { get; set; } = new();
        public List<PayrollDeptItemModel> Departments { get; set; } = new();
        public List<PayrollDesigItemModel> Designations { get; set; } = new();
    }
}