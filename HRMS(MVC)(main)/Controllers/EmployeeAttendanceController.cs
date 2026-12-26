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
    public class EmployeeAttendanceController : Controller
    {
        private readonly IEmployeeAttendanceService _attendanceService;

        public EmployeeAttendanceController(IEmployeeAttendanceService attendanceService)
        {
            _attendanceService = attendanceService;
        }

        private int GetCurrentUserId()
        {
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        [HttpGet]
        public IActionResult Index(DateTime? startDate, DateTime? endDate, string? status, string? sortOrder)
        {
            int userId = GetCurrentUserId();
            string cleanStatus = string.IsNullOrWhiteSpace(status) ? "All" : status;
            string cleanSort = sortOrder == "ASC" ? "ASC" : "DESC";

            var vm = new EmployeeAttendancePageViewModel
            {
                Summary = _attendanceService.GetEmployeeSummary(userId),
                History = _attendanceService.GetAttendanceHistory(
                    userId,
                    startDate?.Date,
                    endDate?.Date,
                    cleanStatus,
                    null,
                    cleanSort),
                StartDate = startDate?.Date,
                EndDate = endDate?.Date,
                StatusFilter = cleanStatus,
                SortOrder = cleanSort,
                CurrentDateTimeText = DateTime.Now.ToString("hh:mm tt, dd MMM yyyy"),
                CurrentDateText = DateTime.Now.ToString("dd MMM yyyy"),
                Message = TempData["Message"]?.ToString(),
                MessageType = TempData["MessageType"]?.ToString() ?? "alert-success"
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Punch(string? punchAction, DateTime? startDate, DateTime? endDate, string? status, string? sortOrder)
        {
            int userId = GetCurrentUserId();
            string message;

            switch ((punchAction ?? "").Trim())
            {
                case "Check-In":
                    message = _attendanceService.CheckIn(userId);
                    break;
                case "Lunch In":
                    message = _attendanceService.PunchLunch(userId, false);
                    break;
                case "Lunch Out":
                    message = _attendanceService.PunchLunch(userId, true);
                    break;
                case "Check Out":
                    message = _attendanceService.CheckOut(userId);
                    break;
                default:
                    return RedirectToAction(nameof(Index), new { startDate, endDate, status, sortOrder });
            }

            string lowerMsg = message.ToLowerInvariant();
            bool isWarning = lowerMsg.Contains("already") || lowerMsg.Contains("first") || lowerMsg.Contains("unable") || lowerMsg.Contains("error") || lowerMsg.Contains("not ");

            TempData["Message"] = message;
            TempData["MessageType"] = isWarning ? "alert-warning" : "alert-success";

            return RedirectToAction(nameof(Index), new { startDate, endDate, status, sortOrder });
        }

        [HttpGet]
        public IActionResult ExportCsv(DateTime? startDate, DateTime? endDate, string? status, string? sortOrder)
        {
            int userId = GetCurrentUserId();
            string cleanStatus = string.IsNullOrWhiteSpace(status) ? "All" : status;
            string cleanSort = sortOrder == "ASC" ? "ASC" : "DESC";

            var list = _attendanceService.GetAttendanceHistory(
                userId, startDate?.Date, endDate?.Date, cleanStatus, null, cleanSort);

            var sb = new StringBuilder();
            sb.AppendLine("Date,Check In,Status,Check Out,Break Hours,Late (Min),Overtime Hours,Production Hours");

            foreach (var row in list)
            {
                string checkIn = row.CheckIn.HasValue ? row.CheckIn.Value.ToString("hh:mm tt") : "-";
                string checkOut = row.CheckOut.HasValue ? row.CheckOut.Value.ToString("hh:mm tt") : "-";
                decimal overtime = row.ProductionHours > 8m ? row.ProductionHours - 8m : 0m;

                sb.AppendLine(string.Format(
                    "\"{0:yyyy-MM-dd}\",\"{1}\",\"{2}\",\"{3}\",\"{4:0.00}\",\"{5}\",\"{6:0.00}\",\"{7:0.00}\"",
                    row.Date, checkIn, row.Status, checkOut, row.BreakHours, row.Late, overtime, row.ProductionHours));
            }

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "text/csv", "EmployeeAttendance.csv");
        }

        [HttpGet]
        public IActionResult ExportExcel(DateTime? startDate, DateTime? endDate, string? status, string? sortOrder)
        {
            int userId = GetCurrentUserId();
            string cleanStatus = string.IsNullOrWhiteSpace(status) ? "All" : status;
            string cleanSort = sortOrder == "ASC" ? "ASC" : "DESC";

            var list = _attendanceService.GetAttendanceHistory(
                userId, startDate?.Date, endDate?.Date, cleanStatus, null, cleanSort);

            var sb = new StringBuilder();
            sb.Append("<table border='1'>");
            sb.Append("<tr><th>Date</th><th>Check In</th><th>Status</th><th>Check Out</th><th>Break</th><th>Late</th><th>Overtime</th><th>Production Hours</th></tr>");

            foreach (var row in list)
            {
                string checkIn = row.CheckIn.HasValue ? row.CheckIn.Value.ToString("hh:mm tt") : "-";
                string checkOut = row.CheckOut.HasValue ? row.CheckOut.Value.ToString("hh:mm tt") : "-";
                decimal overtime = row.ProductionHours > 8m ? row.ProductionHours - 8m : 0m;

                sb.AppendFormat(
                    "<tr><td>{0:yyyy-MM-dd}</td><td>{1}</td><td>{2}</td><td>{3}</td><td>{4:0.00} hrs</td><td>{5} min</td><td>{6:0.00} hrs</td><td>{7:0.00} Hrs</td></tr>",
                    row.Date,
                    WebUtility.HtmlEncode(checkIn),
                    WebUtility.HtmlEncode(row.Status),
                    WebUtility.HtmlEncode(checkOut),
                    row.BreakHours,
                    row.Late,
                    overtime,
                    row.ProductionHours);
            }

            sb.Append("</table>");

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "application/vnd.ms-excel", "EmployeeAttendance.xls");
        }
    }
}