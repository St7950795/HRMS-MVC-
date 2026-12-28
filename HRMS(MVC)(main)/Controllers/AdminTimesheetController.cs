using System.Linq;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminTimesheetController : Controller
    {
        private readonly IAdminTimesheetService _timesheetService;

        public AdminTimesheetController(IAdminTimesheetService timesheetService)
        {
            _timesheetService = timesheetService;
        }

        private string GetCurrentAdminName()
        {
            var name = User.Identity?.Name?.Trim();
            return string.IsNullOrWhiteSpace(name) ? "Admin" : name;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var list = _timesheetService.GetAdminTimesheetList();

            var distinctProjects = list
                .Where(x => !string.IsNullOrWhiteSpace(x.ProjectName))
                .Select(x => x.ProjectName.Trim())
                .Distinct()
                .ToList();

            var vm = new AdminTimesheetPageViewModel
            {
                Timesheets = list,
                Projects = distinctProjects,
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult ApproveSelected(string selectedTimesheetIds)
        {
            string ids = (selectedTimesheetIds ?? "").Trim();

            if (string.IsNullOrWhiteSpace(ids))
            {
                TempData["Message"] = "Please select at least one timesheet.";
                return RedirectToAction(nameof(Index));
            }

            TempData["Message"] = _timesheetService.ApproveSelectedTimesheets(ids, GetCurrentAdminName());
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult RejectSelected(string selectedTimesheetIds)
        {
            string ids = (selectedTimesheetIds ?? "").Trim();

            if (string.IsNullOrWhiteSpace(ids))
            {
                TempData["Message"] = "Please select at least one timesheet.";
                return RedirectToAction(nameof(Index));
            }

            TempData["Message"] = _timesheetService.RejectSelectedTimesheets(ids, GetCurrentAdminName());
            return RedirectToAction(nameof(Index));
        }
    }
}