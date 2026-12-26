using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminTransactionHistoryController : Controller
    {
        private readonly IAdminTransactionHistoryService _historyService;

        public AdminTransactionHistoryController(IAdminTransactionHistoryService historyService)
        {
            _historyService = historyService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = new AdminTransactionHistoryPageViewModel
            {
                Departments = _historyService.GetDistinctDepartments(),
                Designations = _historyService.GetDistinctDesignations(),
                Transactions = _historyService.GetPayslipTransactions(null, null, null, null),
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Delete(int payslipId)
        {
            if (payslipId <= 0)
            {
                return RedirectToAction(nameof(Index));
            }

            TempData["Message"] = _historyService.DeletePayslipTransaction(payslipId);
            return RedirectToAction(nameof(Index));
        }

        [HttpGet]
        public IActionResult ExportCsv(string? month, int? year, string? department, string? designation)
        {
            var rows = _historyService.GetPayslipTransactions(month, year, department, designation);

            var sb = new StringBuilder();
            sb.AppendLine("Emp ID,Employee,Designation,Email,Phone,Department,Generated On,Month / Year,Total Salary,Net Salary");

            foreach (var r in rows)
            {
                sb.AppendLine(string.Format("\"{0}\",\"{1}\",\"{2}\",\"{3}\",\"{4}\",\"{5}\",\"{6}\",\"{7}\",\"{8:0.00}\",\"{9:0.00}\"",
                    r.UserId,
                    r.EmployeeName.Replace("\"", "\"\""),
                    r.DesignationName.Replace("\"", "\"\""),
                    r.Email.Replace("\"", "\"\""),
                    r.PhoneNumber.Replace("\"", "\"\""),
                    r.DepartmentName.Replace("\"", "\"\""),
                    r.GeneratedDate.ToString("dd-MM-yyyy"),
                    r.MonthYearDisplay.Replace("\"", "\"\""),
                    r.TotalSalary,
                    r.NetSalary));
            }

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "text/csv", "TransactionHistory.csv");
        }
    }
}