using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Employee")]
    public class EmployeePayslipController : Controller
    {
        private readonly IEmployeePayslipService _payslipService;

        public EmployeePayslipController(IEmployeePayslipService payslipService)
        {
            _payslipService = payslipService;
        }

        private int GetCurrentUserId()
        {
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        private int GetMonthNumber(string? monthName)
        {
            if (string.IsNullOrWhiteSpace(monthName))
                return 0;

            return monthName.Trim().ToLowerInvariant() switch
            {
                "january" => 1,
                "february" => 2,
                "march" => 3,
                "april" => 4,
                "may" => 5,
                "june" => 6,
                "july" => 7,
                "august" => 8,
                "september" => 9,
                "october" => 10,
                "november" => 11,
                "december" => 12,
                _ => 0
            };
        }

        [HttpGet]
        public IActionResult Index(string? month, int? year)
        {
            int userId = GetCurrentUserId();

            var allPayslips = _payslipService.GetEmployeePayslips(userId)
                .OrderByDescending(x => x.Year)
                .ThenByDescending(x => GetMonthNumber(x.Month))
                .ThenByDescending(x => x.PayslipId)
                .ToList();

            var yearSet = new HashSet<int>();
            int maxYear = Math.Max(2026, DateTime.Now.Year);
            for (int y = 2000; y <= maxYear; y++)
            {
                yearSet.Add(y);
            }

            foreach (var item in allPayslips)
            {
                if (item.Year > 0)
                {
                    yearSet.Add(item.Year);
                }
            }

            var filtered = allPayslips;

            if (!string.IsNullOrWhiteSpace(month))
            {
                filtered = filtered
                    .Where(x => string.Equals(x.Month, month, StringComparison.OrdinalIgnoreCase))
                    .ToList();
            }

            if (year.HasValue && year.Value > 0)
            {
                filtered = filtered
                    .Where(x => x.Year == year.Value)
                    .ToList();
            }

            var vm = new EmployeePayslipPageViewModel
            {
                SelectedMonth = month ?? "",
                SelectedYear = (year.HasValue && year.Value > 0) ? year : null,
                Years = yearSet.OrderByDescending(y => y).ToList(),
                Payslips = filtered
            };

            return View(vm);
        }
    }
}