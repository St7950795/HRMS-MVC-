using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Manager")]
    public class ManagerTimeSheetController : Controller
    {
        private readonly IManagerTimeSheet _timesheetService;

        public ManagerTimeSheetController(IManagerTimeSheet timesheetService)
        {
            _timesheetService = timesheetService;
        }

        private int GetCurrentManagerId()
        {
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        [HttpGet]
        public IActionResult Index()
        {
            int managerId = GetCurrentManagerId();

            var vm = new ManagerTimesheetPageViewModel
            {
                Projects = _timesheetService.GetProjects(),
                Timesheets = _timesheetService.GetManagerTimesheets(managerId),
                Message = TempData["Message"]?.ToString(),
                MessageType = TempData["MessageType"]?.ToString() ?? "alert-info"
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult ApproveSelected(string selectedIds)
        {
            if (string.IsNullOrWhiteSpace(selectedIds))
            {
                TempData["Message"] = "Please select at least one timesheet.";
                TempData["MessageType"] = "alert-warning";
                return RedirectToAction(nameof(Index));
            }

            int managerId = GetCurrentManagerId();
            TempData["Message"] = _timesheetService.ApproveSelectedTimesheets(selectedIds, managerId);
            TempData["MessageType"] = "alert-success";
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult RejectSelected(string selectedIds)
        {
            if (string.IsNullOrWhiteSpace(selectedIds))
            {
                TempData["Message"] = "Please select at least one timesheet.";
                TempData["MessageType"] = "alert-warning";
                return RedirectToAction(nameof(Index));
            }

            int managerId = GetCurrentManagerId();
            TempData["Message"] = _timesheetService.RejectSelectedTimesheets(selectedIds, managerId);
            TempData["MessageType"] = "alert-success";
            return RedirectToAction(nameof(Index));
        }
    }
}