using System;
using System.Linq;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminAttendanceController : Controller
    {
        private readonly IAdminAttendanceService _attendanceService;

        public AdminAttendanceController(IAdminAttendanceService attendanceService)
        {
            _attendanceService = attendanceService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var attendanceList = _attendanceService.GetAdminAttendanceList();
            DateTime today = DateTime.Today;

            var vm = new AdminAttendancePageViewModel
            {
                Summary = _attendanceService.GetTodayDashboard(),
                Departments = _attendanceService.GetDepartments(),
                AttendanceList = attendanceList,
                TodayAbsentees = attendanceList
                    .Where(x => x.Date.Date == today &&
                                x.Status.Equals("Absent", StringComparison.OrdinalIgnoreCase))
                    .Take(6)
                    .ToList(),
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Update(
            int attendanceId,
            string date,
            string? checkIn,
            string? checkOut,
            decimal breakHours,
            int late,
            decimal productionHours,
            string status)
        {
            if (attendanceId <= 0 || !DateTime.TryParse(date, out DateTime parsedDate))
            {
                TempData["Message"] = "Invalid attendance data.";
                return RedirectToAction(nameof(Index));
            }

            DateTime? checkInDt = null;
            if (!string.IsNullOrWhiteSpace(checkIn) && TimeSpan.TryParse(checkIn, out TimeSpan checkInTs))
            {
                checkInDt = parsedDate.Date.Add(checkInTs);
            }

            DateTime? checkOutDt = null;
            if (!string.IsNullOrWhiteSpace(checkOut) && TimeSpan.TryParse(checkOut, out TimeSpan checkOutTs))
            {
                checkOutDt = parsedDate.Date.Add(checkOutTs);
            }

            var obj = new AdminAttendanceModel
            {
                AttendanceId = attendanceId,
                Date = parsedDate,
                CheckIn = checkInDt,
                CheckOut = checkOutDt,
                BreakHours = breakHours,
                Late = late,
                ProductionHours = productionHours,
                Status = string.IsNullOrWhiteSpace(status) ? "Absent" : status
            };

            TempData["Message"] = _attendanceService.UpdateAttendance(obj);
            return RedirectToAction(nameof(Index));
        }
    }
}