using System;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminLeaveSettingController : Controller
    {
        private readonly IAdminLeaveSettingService _leaveSettingService;

        public AdminLeaveSettingController(IAdminLeaveSettingService leaveSettingService)
        {
            _leaveSettingService = leaveSettingService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = new AdminLeaveSettingPageViewModel
            {
                LeaveSettings = _leaveSettingService.GetLeaveSettings(),
                Departments = _leaveSettingService.GetDepartments(),
                SuccessMessage = TempData["SuccessMessage"]?.ToString(),
                ErrorMessage = TempData["ErrorMessage"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult ToggleStatus(int leaveTypeId)
        {
            TempData["SuccessMessage"] = _leaveSettingService.ToggleLeaveTypeStatus(leaveTypeId);
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult UpdateSettings(int leaveTypeId, string leaveType, string status)
        {
            if (leaveTypeId <= 0)
            {
                TempData["ErrorMessage"] = "Invalid Leave Type selected.";
                return RedirectToAction(nameof(Index));
            }

            string leaveTypeName = (leaveType ?? "").Trim();
            if (string.IsNullOrWhiteSpace(leaveTypeName))
            {
                TempData["ErrorMessage"] = "Please enter Leave Type name.";
                return RedirectToAction(nameof(Index));
            }

            string msg = _leaveSettingService.UpdateLeaveType(leaveTypeId, leaveTypeName, status);

            if (msg.IndexOf("Successfully", StringComparison.OrdinalIgnoreCase) >= 0)
            {
                TempData["SuccessMessage"] = msg;
            }
            else
            {
                TempData["ErrorMessage"] = msg;
            }

            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult SaveCustomPolicy(int leaveTypeId, int? departmentId, int? leavesCount)
        {
            if (leaveTypeId <= 0)
            {
                TempData["ErrorMessage"] = "Invalid Leave Type selected.";
                return RedirectToAction(nameof(Index));
            }

            if (!departmentId.HasValue || departmentId.Value <= 0)
            {
                TempData["ErrorMessage"] = "Please select a Department.";
                return RedirectToAction(nameof(Index));
            }

            if (!leavesCount.HasValue || leavesCount.Value <= 0)
            {
                TempData["ErrorMessage"] = "Please enter Number of Days greater than zero.";
                return RedirectToAction(nameof(Index));
            }

            string msg = _leaveSettingService.SaveCustomPolicy(departmentId.Value, leaveTypeId, leavesCount.Value);

            if (msg.IndexOf("Successfully", StringComparison.OrdinalIgnoreCase) >= 0)
            {
                TempData["SuccessMessage"] = msg;
            }
            else
            {
                TempData["ErrorMessage"] = msg;
            }

            return RedirectToAction(nameof(Index));
        }
    }
}