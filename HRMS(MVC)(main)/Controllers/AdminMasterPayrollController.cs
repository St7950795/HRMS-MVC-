using System.Collections.Generic;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminMasterPayrollController : Controller
    {
        private readonly IMasterPayrollService _payrollService;

        public AdminMasterPayrollController(IMasterPayrollService payrollService)
        {
            _payrollService = payrollService;
        }

        private string GetCurrentAdminName()
        {
            var name = User.Identity?.Name?.Trim();
            return string.IsNullOrWhiteSpace(name) ? "Admin" : name;
        }

        private string NormalizeMode(string? mode)
        {
            return mode switch
            {
                "Earning" => "Earning",
                "DeductionType" => "DeductionType",
                "Deduction" => "Deduction",
                _ => "EarningType"
            };
        }

        [HttpGet]
        public IActionResult Index(string? mode)
        {
            string currentMode = NormalizeMode(mode);

            var vm = new AdminMasterPayrollPageViewModel
            {
                CurrentMode = currentMode,
                Message = TempData["Message"]?.ToString(),
                Departments = _payrollService.GetDepartments(),
                Designations = _payrollService.GetAllDesignations()
            };

            if (currentMode == "EarningType")
            {
                vm.TopAddText = "Add Earning Type";
                vm.TypeColHeader = "Earning Type Name";
                vm.AddTypeModalTitle = "Add Earning Type";
                vm.AddTypeFieldLabel = "Earning Name";
                vm.AddTypeSubmitText = "Add Earning Type";
                vm.EditTypeModalTitle = "Edit Earning Type";
                vm.EditTypeFieldLabel = "Earning Name";
                vm.EditTypeSubmitText = "Save Changes";

                foreach (var item in _payrollService.GetEarningTypes())
                {
                    vm.Rows.Add(new MasterPayrollRowItem
                    {
                        Id = item.EarntypeId,
                        TypeId = item.EarntypeId,
                        Name = item.EarningName,
                        PercentageText = ""
                    });
                }
            }
            else if (currentMode == "Earning")
            {
                vm.TopAddText = "Add Earning";
                vm.RuleNameHeader = "Earning";
                vm.RulePctHeader = "Earning Percentage";
                vm.AddRuleModalTitle = "Add Earning";
                vm.AddRuleNameLabel = "Earning Name";
                vm.AddRulePctLabel = "Earning Percentage";
                vm.AddRuleSubmitText = "Add Earning";
                vm.RuleTypePlaceholder = "Select an Earning";
                vm.EditRuleModalTitle = "Edit Earning";
                vm.EditRuleNameLabel = "Earning Name";
                vm.EditRulePctLabel = "Earning Percentage";
                vm.EditRuleSubmitText = "Save Changes";

                foreach (var t in _payrollService.GetEarningTypes())
                {
                    vm.RuleTypeOptions.Add(new MasterPayrollRuleTypeOptionModel
                    {
                        Id = t.EarntypeId,
                        Name = t.EarningName
                    });
                }

                foreach (var item in _payrollService.GetEarnings())
                {
                    vm.Rows.Add(new MasterPayrollRowItem
                    {
                        Id = item.EarningsId,
                        TypeId = item.EarntypeId,
                        Name = item.EarningName,
                        PercentageText = item.EarningsPercentage.ToString("0.##"),
                        DepartmentId = item.DepartmentId,
                        DepartmentName = item.DepartmentName,
                        DesignationId = item.DesignationId,
                        DesignationName = item.DesignationName
                    });
                }
            }
            else if (currentMode == "DeductionType")
            {
                vm.TopAddText = "Add Deduction Type";
                vm.TypeColHeader = "Deduction Type Name";
                vm.AddTypeModalTitle = "Add Deduction Type";
                vm.AddTypeFieldLabel = "Deduction Name";
                vm.AddTypeSubmitText = "Add Deduction Type";
                vm.EditTypeModalTitle = "Edit Deduction Type";
                vm.EditTypeFieldLabel = "Deduction Name";
                vm.EditTypeSubmitText = "Save Changes";

                foreach (var item in _payrollService.GetDeductionTypes())
                {
                    vm.Rows.Add(new MasterPayrollRowItem
                    {
                        Id = item.DeductionTypeId,
                        TypeId = item.DeductionTypeId,
                        Name = item.DeductionsName,
                        PercentageText = ""
                    });
                }
            }
            else if (currentMode == "Deduction")
            {
                vm.TopAddText = "Add Deduction";
                vm.RuleNameHeader = "Deduction";
                vm.RulePctHeader = "Deduction Percentage";
                vm.AddRuleModalTitle = "Add Deduction";
                vm.AddRuleNameLabel = "Deduction Name";
                vm.AddRulePctLabel = "Deduction Percentage";
                vm.AddRuleSubmitText = "Add Deduction";
                vm.RuleTypePlaceholder = "Select a Deduction";
                vm.EditRuleModalTitle = "Edit Deduction";
                vm.EditRuleNameLabel = "Deduction Name";
                vm.EditRulePctLabel = "Deduction Percentage";
                vm.EditRuleSubmitText = "Save Changes";

                foreach (var t in _payrollService.GetDeductionTypes())
                {
                    vm.RuleTypeOptions.Add(new MasterPayrollRuleTypeOptionModel
                    {
                        Id = t.DeductionTypeId,
                        Name = t.DeductionsName
                    });
                }

                foreach (var item in _payrollService.GetDeductions())
                {
                    vm.Rows.Add(new MasterPayrollRowItem
                    {
                        Id = item.DeductionId,
                        TypeId = item.DeductionTypeId,
                        Name = item.DeductionsName,
                        PercentageText = item.DeductionPercentage.ToString("0.##"),
                        DepartmentId = item.DepartmentId,
                        DepartmentName = item.DepartmentName,
                        DesignationId = item.DesignationId,
                        DesignationName = item.DesignationName
                    });
                }
            }

            return View(vm);
        }

        [HttpPost]
        public IActionResult AddType(string? mode, string? typeName)
        {
            string currentMode = NormalizeMode(mode);
            string name = (typeName ?? "").Trim();

            TempData["Message"] = currentMode == "DeductionType"
                ? _payrollService.AddDeductionType(name)
                : _payrollService.AddEarningType(name);

            return RedirectToAction(nameof(Index), new { mode = currentMode });
        }

        [HttpPost]
        public IActionResult EditType(string? mode, int id, string? typeName)
        {
            string currentMode = NormalizeMode(mode);

            if (id <= 0)
            {
                TempData["Message"] = "Invalid record selected for edit.";
                return RedirectToAction(nameof(Index), new { mode = currentMode });
            }

            string name = (typeName ?? "").Trim();

            TempData["Message"] = currentMode == "DeductionType"
                ? _payrollService.UpdateDeductionType(id, name)
                : _payrollService.UpdateEarningType(id, name);

            return RedirectToAction(nameof(Index), new { mode = currentMode });
        }

        [HttpPost]
        public IActionResult AddRule(string? mode, int? typeId, string? percentage, int? departmentId, int? designationId)
        {
            string currentMode = NormalizeMode(mode);

            if (!typeId.HasValue || typeId.Value <= 0 ||
                !departmentId.HasValue || departmentId.Value <= 0 ||
                !designationId.HasValue || designationId.Value <= 0)
            {
                TempData["Message"] = "Please select Type, Department, and Designation.";
                return RedirectToAction(nameof(Index), new { mode = currentMode });
            }

            if (!decimal.TryParse((percentage ?? "").Trim(), out decimal pct))
            {
                TempData["Message"] = "Please enter a valid percentage.";
                return RedirectToAction(nameof(Index), new { mode = currentMode });
            }

            string admin = GetCurrentAdminName();

            TempData["Message"] = currentMode == "Deduction"
                ? _payrollService.AddDeduction(typeId.Value, pct, departmentId.Value, designationId.Value, admin)
                : _payrollService.AddEarning(typeId.Value, pct, departmentId.Value, designationId.Value, admin);

            return RedirectToAction(nameof(Index), new { mode = currentMode });
        }

        [HttpPost]
        public IActionResult EditRule(string? mode, int id, int? typeId, string? percentage, int? departmentId, int? designationId, int? fallbackDesignationId)
        {
            string currentMode = NormalizeMode(mode);

            if (id <= 0 || !typeId.HasValue || typeId.Value <= 0 || !departmentId.HasValue || departmentId.Value <= 0)
            {
                TempData["Message"] = "Please select valid Type and Department.";
                return RedirectToAction(nameof(Index), new { mode = currentMode });
            }

            int finalDesigId = (designationId.HasValue && designationId.Value > 0)
                ? designationId.Value
                : (fallbackDesignationId ?? 0);

            if (finalDesigId <= 0)
            {
                TempData["Message"] = "Please select a valid Designation.";
                return RedirectToAction(nameof(Index), new { mode = currentMode });
            }

            if (!decimal.TryParse((percentage ?? "").Trim(), out decimal pct))
            {
                TempData["Message"] = "Please enter a valid percentage.";
                return RedirectToAction(nameof(Index), new { mode = currentMode });
            }

            string admin = GetCurrentAdminName();

            TempData["Message"] = currentMode == "Deduction"
                ? _payrollService.UpdateDeduction(id, typeId.Value, pct, departmentId.Value, finalDesigId, admin)
                : _payrollService.UpdateEarning(id, typeId.Value, pct, departmentId.Value, finalDesigId, admin);

            return RedirectToAction(nameof(Index), new { mode = currentMode });
        }

        [HttpPost]
        public IActionResult Delete(string? mode, int id)
        {
            string currentMode = NormalizeMode(mode);
            string msg;

            if (currentMode == "EarningType")
                msg = _payrollService.DeleteEarningType(id);
            else if (currentMode == "Earning")
                msg = _payrollService.DeleteEarning(id);
            else if (currentMode == "DeductionType")
                msg = _payrollService.DeleteDeductionType(id);
            else
                msg = _payrollService.DeleteDeduction(id);

            TempData["Message"] = msg;
            return RedirectToAction(nameof(Index), new { mode = currentMode });
        }
    }
}