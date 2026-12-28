using System;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminAllocateLeaveController : Controller
    {
        private readonly IAdminAllocateLeaveService _allocateLeaveService;

        public AdminAllocateLeaveController(IAdminAllocateLeaveService allocateLeaveService)
        {
            _allocateLeaveService = allocateLeaveService;
        }

        private AdminAllocateLeavePageViewModel BuildViewModel(
            int? departmentId = null,
            int? leaveTypeId = null,
            int? leavesCount = null,
            string? successMessage = null,
            string? errorMessage = null)
        {
            return new AdminAllocateLeavePageViewModel
            {
                DepartmentId = departmentId,
                LeaveTypeId = leaveTypeId,
                LeavesCount = leavesCount,
                SuccessMessage = successMessage,
                ErrorMessage = errorMessage,
                Departments = _allocateLeaveService.GetDepartments(),
                LeaveTypes = _allocateLeaveService.GetLeaveTypes()
            };
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = BuildViewModel(
                successMessage: TempData["SuccessMessage"]?.ToString(),
                errorMessage: TempData["ErrorMessage"]?.ToString()
            );

            return View(vm);
        }

        [HttpPost]
        public IActionResult Allocate(int? departmentId, int? leaveTypeId, int? leavesCount)
        {
            if (!departmentId.HasValue || departmentId.Value <= 0)
            {
                return View(nameof(Index), BuildViewModel(
                    departmentId, leaveTypeId, leavesCount,
                    errorMessage: "Please select a Department."));
            }

            if (!leaveTypeId.HasValue || leaveTypeId.Value <= 0)
            {
                return View(nameof(Index), BuildViewModel(
                    departmentId, leaveTypeId, leavesCount,
                    errorMessage: "Please select a Leave Type."));
            }

            if (!leavesCount.HasValue || leavesCount.Value <= 0)
            {
                return View(nameof(Index), BuildViewModel(
                    departmentId, leaveTypeId, leavesCount,
                    errorMessage: "Please enter a valid Number of Leaves greater than zero."));
            }

            var model = new AdminAllocateLeaveModel
            {
                DepartmentId = departmentId.Value,
                LeaveTypeId = leaveTypeId.Value,
                LeavesCount = leavesCount.Value
            };

            string resultMessage = _allocateLeaveService.AllocateDepartmentLeave(model);

            if (resultMessage.IndexOf("Successfully", StringComparison.OrdinalIgnoreCase) >= 0)
            {
                TempData["SuccessMessage"] = resultMessage;
                return RedirectToAction(nameof(Index));
            }

            return View(nameof(Index), BuildViewModel(
                departmentId, leaveTypeId, leavesCount,
                errorMessage: resultMessage));
        }
    }
}