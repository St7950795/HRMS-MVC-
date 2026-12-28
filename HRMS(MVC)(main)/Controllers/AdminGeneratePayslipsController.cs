using System;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminGeneratePayslipsController : Controller
    {
        private readonly IAdminGeneratePayslipService _payslipService;

        public AdminGeneratePayslipsController(IAdminGeneratePayslipService payslipService)
        {
            _payslipService = payslipService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = new AdminGeneratePayslipsPageViewModel
            {
                YearInput = DateTime.Today.Year.ToString(),
                Employees = _payslipService.GetEmployeesForPayslip()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Generate(string? selectedEmployee, string? selectedMonth, string? yearInput)
        {
            var vm = new AdminGeneratePayslipsPageViewModel
            {
                SelectedEmployee = (selectedEmployee ?? "").Trim(),
                SelectedMonth = (selectedMonth ?? "").Trim(),
                YearInput = (yearInput ?? "").Trim(),
                Employees = _payslipService.GetEmployeesForPayslip()
            };

            if (string.IsNullOrWhiteSpace(vm.SelectedEmployee))
            {
                vm.Message = "Please select an employee or All Employees.";
                return View(nameof(Index), vm);
            }

            if (string.IsNullOrWhiteSpace(vm.SelectedMonth))
            {
                vm.Message = "Please select a month.";
                return View(nameof(Index), vm);
            }

            if (!int.TryParse(vm.YearInput, out int year) || year < 2000 || year > 2100)
            {
                vm.Message = "Please enter a valid year.";
                return View(nameof(Index), vm);
            }

            int? targetUserId = null;
            if (vm.SelectedEmployee != "0")
            {
                if (!int.TryParse(vm.SelectedEmployee, out int parsedUserId) || parsedUserId <= 0)
                {
                    vm.Message = "Please select a valid employee.";
                    return View(nameof(Index), vm);
                }
                targetUserId = parsedUserId;
            }

            vm.Message = _payslipService.GeneratePayslips(targetUserId, vm.SelectedMonth, year);
            vm.GeneratedPayslips = _payslipService.GetGeneratedPayslips(targetUserId, vm.SelectedMonth, year);
            vm.ShowGeneratedPayslips = true;

            return View(nameof(Index), vm);
        }
    }
}