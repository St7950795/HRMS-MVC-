using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminLeaveTypeController : Controller
    {
        private readonly IAdminLeaveTypeService _leaveTypeService;

        public AdminLeaveTypeController(IAdminLeaveTypeService leaveTypeService)
        {
            _leaveTypeService = leaveTypeService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = new AdminLeaveTypePageViewModel
            {
                LeaveTypes = _leaveTypeService.GetLeaveTypes(),
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Add(string leaveType)
        {
            string leaveTypeName = (leaveType ?? "").Trim();

            if (string.IsNullOrWhiteSpace(leaveTypeName))
            {
                TempData["Message"] = "Please enter Leave Type.";
                return RedirectToAction(nameof(Index));
            }

            TempData["Message"] = _leaveTypeService.AddLeaveType(leaveTypeName, "Active");
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult Delete(int leaveTypeId)
        {
            TempData["Message"] = _leaveTypeService.DeleteLeaveType(leaveTypeId);
            return RedirectToAction(nameof(Index));
        }
    }
}