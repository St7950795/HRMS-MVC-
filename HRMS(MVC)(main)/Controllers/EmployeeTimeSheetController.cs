using System;
using System.Net;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Employee")]
    public class EmployeeTimeSheetController : Controller
    {
        private readonly IEmployeeTimesheetService _timesheetService;

        public EmployeeTimeSheetController(IEmployeeTimesheetService timesheetService)
        {
            _timesheetService = timesheetService;
        }

        private int GetCurrentUserId()
        {
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        [HttpGet]
        public IActionResult Index(string? period, string? search, string? sortOrder)
        {
            int userId = GetCurrentUserId();
            string cleanPeriod = string.IsNullOrWhiteSpace(period) ? "All" : period;
            string cleanSearch = search ?? "";
            string cleanSort = sortOrder == "ASC" || sortOrder == "DESC" ? sortOrder : "";

            var vm = new EmployeeTimesheetPageViewModel
            {
                Projects = _timesheetService.GetProjects(),
                Timesheets = _timesheetService.GetTimesheetList(userId, "All", cleanSearch, cleanSort),
                SelectedPeriod = cleanPeriod,
                SearchProject = cleanSearch,
                SortOrder = cleanSort,
                DefaultWorkDate = DateTime.Now.ToString("yyyy-MM-dd"),
                Message = TempData["Message"]?.ToString(),
                MessageType = TempData["MessageType"]?.ToString() ?? "alert-success"
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Add(int? projectId, DateTime? workDate, decimal? workHours, string? period, string? search, string? sortOrder)
        {
            if (!projectId.HasValue || projectId.Value <= 0)
            {
                TempData["Message"] = "Please select a project.";
                TempData["MessageType"] = "alert-warning";
                return RedirectToAction(nameof(Index), new { period, search, sortOrder });
            }

            if (!workDate.HasValue)
            {
                TempData["Message"] = "Please select a valid date.";
                TempData["MessageType"] = "alert-warning";
                return RedirectToAction(nameof(Index), new { period, search, sortOrder });
            }

            if (!workHours.HasValue || workHours.Value <= 0m)
            {
                TempData["Message"] = "Please enter valid worked hours.";
                TempData["MessageType"] = "alert-warning";
                return RedirectToAction(nameof(Index), new { period, search, sortOrder });
            }

            int userId = GetCurrentUserId();
            string msg = _timesheetService.AddTimesheet(userId, projectId.Value, workDate.Value, workHours.Value);

            TempData["Message"] = msg;
            TempData["MessageType"] = msg.IndexOf("Successfully", StringComparison.OrdinalIgnoreCase) >= 0
                ? "alert-success"
                : "alert-warning";

            return RedirectToAction(nameof(Index), new { period, search, sortOrder });
        }

        [HttpPost]
        public IActionResult SendForApproval(string? selectedIds, string? period, string? search, string? sortOrder)
        {
            if (string.IsNullOrWhiteSpace(selectedIds))
            {
                TempData["Message"] = "Please select at least one timesheet.";
                TempData["MessageType"] = "alert-warning";
                return RedirectToAction(nameof(Index), new { period, search, sortOrder });
            }

            int userId = GetCurrentUserId();
            string msg = _timesheetService.SendForApproval(userId, selectedIds);

            TempData["Message"] = msg;
            TempData["MessageType"] = "alert-success";

            return RedirectToAction(nameof(Index), new { period, search, sortOrder });
        }

        [HttpGet]
        public IActionResult ExportCsv(string? period, string? search)
        {
            int userId = GetCurrentUserId();
            string cleanPeriod = string.IsNullOrWhiteSpace(period) ? "All" : period;
            var list = _timesheetService.GetTimesheetExport(userId, cleanPeriod, search);

            var sb = new StringBuilder();
            sb.AppendLine("Employee,Project,Date,Worked Hours,Status");

            foreach (var row in list)
            {
                sb.AppendLine(string.Format(
                    "\"{0}\",\"{1}\",\"{2:dd/MM/yyyy}\",\"{3:0.##}\",\"{4}\"",
                    row.EmployeeName,
                    row.ProjectName,
                    row.CreatedAt,
                    row.WorkHours,
                    row.Status));
            }

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "text/csv", "EmployeeTimesheets.csv");
        }

        [HttpGet]
        public IActionResult ExportExcel(string? period, string? search)
        {
            int userId = GetCurrentUserId();
            string cleanPeriod = string.IsNullOrWhiteSpace(period) ? "All" : period;
            var list = _timesheetService.GetTimesheetExport(userId, cleanPeriod, search);

            var sb = new StringBuilder();
            sb.Append("<table border='1'><tr><th>Employee</th><th>Project</th><th>Date</th><th>Worked Hours</th><th>Status</th></tr>");

            foreach (var row in list)
            {
                sb.AppendFormat(
                    "<tr><td>{0}</td><td>{1}</td><td>{2:dd/MM/yyyy}</td><td>{3:0.##}</td><td>{4}</td></tr>",
                    WebUtility.HtmlEncode(row.EmployeeName),
                    WebUtility.HtmlEncode(row.ProjectName),
                    row.CreatedAt,
                    row.WorkHours,
                    WebUtility.HtmlEncode(row.Status));
            }

            sb.Append("</table>");

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "application/vnd.ms-excel", "EmployeeTimesheets.xls");
        }
    }
}