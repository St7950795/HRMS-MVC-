using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Manager")]
    public class ManagerLeaveAllocationController : Controller
    {
        private readonly IManagerLeaveService _leaveService;

        public ManagerLeaveAllocationController(IManagerLeaveService leaveService)
        {
            _leaveService = leaveService;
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
            int deptId = _leaveService.GetManagerDepartmentId(managerId);

            var vm = new LeaveAllocationPageViewModel
            {
                Message = TempData["Message"]?.ToString(),
                Items = deptId > 0 ? _leaveService.GetDepartmentLeaveDetails(deptId) : new()
            };

            if (deptId <= 0)
            {
                vm.Message = "Your account is missing a department.";
            }

            return View(vm);
        }

        [HttpPost]
        public IActionResult Update(int departmentLeavesId, int leavesCount, string status)
        {
            if (departmentLeavesId <= 0)
            {
                TempData["Message"] = "Invalid department leave ID.";
            }
            else if (leavesCount < 0)
            {
                TempData["Message"] = "Please enter a valid number of leaves.";
            }
            else
            {
                TempData["Message"] = _leaveService.UpdateDepartmentLeave(departmentLeavesId, leavesCount, status);
            }

            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        public IActionResult Delete(int departmentLeavesId)
        {
            if (departmentLeavesId <= 0)
            {
                TempData["Message"] = "Invalid department leave ID.";
            }
            else
            {
                TempData["Message"] = _leaveService.DeleteDepartmentLeave(departmentLeavesId);
            }

            return RedirectToAction(nameof(Index));
        }
    }
}