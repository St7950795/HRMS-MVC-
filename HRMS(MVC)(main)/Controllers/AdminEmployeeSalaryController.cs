using System;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminEmployeeSalaryController : Controller
    {
        private readonly IAdminEmployeeSalaryService _salaryService;

        public AdminEmployeeSalaryController(IAdminEmployeeSalaryService salaryService)
        {
            _salaryService = salaryService;
        }

        private AdminEmployeeSalaryPageViewModel BuildViewModel(
            int? userId = null,
            string? totalSalary = null,
            string? successMessage = null,
            string? errorMessage = null)
        {
            var vm = new AdminEmployeeSalaryPageViewModel
            {
                SelectedUserId = userId,
                TotalSalaryInput = totalSalary,
                SuccessMessage = successMessage,
                ErrorMessage = errorMessage,
                Employees = _salaryService.GetEmployees()
            };

            if (userId.HasValue && userId.Value > 0)
            {
                decimal parsedSalary = 0m;
                decimal.TryParse((totalSalary ?? "").Trim(), out parsedSalary);

                var calc = _salaryService.GetEmployeeSalaryBreakdown(userId.Value, parsedSalary);

                if (!string.IsNullOrWhiteSpace(calc.Message))
                {
                    vm.ErrorMessage = calc.Message;
                    vm.Earnings = _salaryService.GetMasterEarningsPreview();
                    vm.Deductions = _salaryService.GetMasterDeductionsPreview();
                }
                else
                {
                    vm.Earnings = calc.Earnings;
                    vm.Deductions = calc.Deductions;
                }
            }
            else
            {
                vm.Earnings = _salaryService.GetMasterEarningsPreview();
                vm.Deductions = _salaryService.GetMasterDeductionsPreview();
            }

            return vm;
        }

        [HttpGet]
        public IActionResult Index(int? userId, string? totalSalary)
        {
            var vm = BuildViewModel(
                userId: userId,
                totalSalary: totalSalary,
                successMessage: TempData["SuccessMessage"]?.ToString(),
                errorMessage: TempData["ErrorMessage"]?.ToString()
            );

            return View(vm);
        }

        [HttpPost]
        public IActionResult Save(int? userId, string? totalSalary)
        {
            if (!userId.HasValue || userId.Value <= 0)
            {
                return View(nameof(Index), BuildViewModel(
                    userId: userId,
                    totalSalary: totalSalary,
                    errorMessage: "Please select an Employee."));
            }

            if (!decimal.TryParse((totalSalary ?? "").Trim(), out decimal parsedSalary) || parsedSalary <= 0)
            {
                return View(nameof(Index), BuildViewModel(
                    userId: userId,
                    totalSalary: totalSalary,
                    errorMessage: "Please enter a valid Total Salary greater than zero."));
            }

            string msg = _salaryService.AddEmployeeSalary(userId.Value, parsedSalary);

            if (msg.IndexOf("Successfully", StringComparison.OrdinalIgnoreCase) >= 0)
            {
                TempData["SuccessMessage"] = msg;
                return RedirectToAction(nameof(Index));
            }

            return View(nameof(Index), BuildViewModel(
                userId: userId,
                totalSalary: totalSalary,
                errorMessage: msg));
        }
    }
}