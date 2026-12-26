using System;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminEmployeeSalaryListController : Controller
    {
        private readonly IAdminEmployeeSalaryListService _salaryListService;

        public AdminEmployeeSalaryListController(IAdminEmployeeSalaryListService salaryListService)
        {
            _salaryListService = salaryListService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = new AdminEmployeeSalaryListPageViewModel
            {
                Salaries = _salaryListService.GetEmployeeSalaries(null, null, null),
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Delete(int salaryId)
        {
            if (salaryId <= 0)
            {
                return RedirectToAction(nameof(Index));
            }

            TempData["Message"] = _salaryListService.DeleteEmployeeSalary(salaryId);
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult GenerateSelectedPayslips(string? selectedUserIds)
        {
            string rawIds = (selectedUserIds ?? "").Trim();
            if (string.IsNullOrWhiteSpace(rawIds))
            {
                TempData["Message"] = "Please select at least one employee.";
                return RedirectToAction(nameof(Index));
            }

            string[] idParts = rawIds.Split(',');
            string monthName = DateTime.Now.ToString("MMMM");
            int yearNum = DateTime.Now.Year;
            int generatedCount = 0;

            foreach (string idStr in idParts)
            {
                if (int.TryParse(idStr.Trim(), out int userId) && userId > 0)
                {
                    string filePath = "/Payslips/Payslip_" + userId + "_" + monthName + "_" + yearNum + ".pdf";
                    _salaryListService.GeneratePayslipForUser(userId, monthName, yearNum, filePath);
                    generatedCount++;
                }
            }

            TempData["Message"] = generatedCount + " Payslip(s) generated successfully for " + monthName + " " + yearNum + ".";
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult GenerateSinglePayslip(int userId)
        {
            if (userId <= 0)
            {
                return RedirectToAction(nameof(Index));
            }

            string monthName = DateTime.Now.ToString("MMMM");
            int yearNum = DateTime.Now.Year;
            string filePath = "/Payslips/Payslip_" + userId + "_" + monthName + "_" + yearNum + ".pdf";

            TempData["Message"] = _salaryListService.GeneratePayslipForUser(userId, monthName, yearNum, filePath);
            return RedirectToAction(nameof(Index));
        }
    }
}