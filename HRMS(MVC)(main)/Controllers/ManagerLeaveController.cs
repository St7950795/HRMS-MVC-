using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Manager")]
    public class ManagerLeaveController : Controller
    {
        private readonly IManagerLeaveService _leaveService;

        public ManagerLeaveController(IManagerLeaveService leaveService)
        {
            _leaveService = leaveService;
        }

        private int GetCurrentManagerId()
        {
            // Login ke time Program.cs me UserId ClaimTypes.NameIdentifier me save hoti hai
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        [HttpGet]
        public IActionResult Index(int? leaveTypeId)
        {
            int managerId = GetCurrentManagerId();

            var vm = new ManagerLeavePageViewModel
            {
                SelectedLeaveTypeId = leaveTypeId,
                LeaveTypes = _leaveService.GetLeaveTypes(),
                LeaveRequests = _leaveService.GetManagerLeaveRequests(managerId, leaveTypeId),
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Approve(int leaveRequestId, int? leaveTypeId)
        {
            int managerId = GetCurrentManagerId();
            TempData["Message"] = _leaveService.ApproveLeaveRequest(leaveRequestId, managerId);
            return RedirectToAction(nameof(Index), new { leaveTypeId });
        }

        [HttpPost]
        public IActionResult Reject(int leaveRequestId, int? leaveTypeId)
        {
            int managerId = GetCurrentManagerId();
            TempData["Message"] = _leaveService.RejectLeaveRequest(leaveRequestId, managerId);
            return RedirectToAction(nameof(Index), new { leaveTypeId });
        }
    }
}