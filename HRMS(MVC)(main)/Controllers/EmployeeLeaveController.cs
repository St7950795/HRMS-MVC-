using System;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Employee")]
    public class EmployeeLeaveController : Controller
    {
        private readonly IEmployeeLeaveService _leaveService;

        public EmployeeLeaveController(IEmployeeLeaveService leaveService)
        {
            _leaveService = leaveService;
        }

        private int GetCurrentEmployeeId()
        {
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        private EmployeeLeavePageViewModel BuildPageViewModel(int userId)
        {
            return new EmployeeLeavePageViewModel
            {
                LeaveSummaries = _leaveService.GetLeaveSummary(userId),
                LeaveRequests = _leaveService.GetLeaveRequests(userId),
                LeaveTypes = _leaveService.GetLeaveTypes(userId)
            };
        }

        [HttpGet]
        public IActionResult Index()
        {
            int userId = GetCurrentEmployeeId();
            var vm = BuildPageViewModel(userId);
            vm.PageMessage = TempData["PageMessage"]?.ToString();
            return View(vm);
        }

        [HttpPost]
        public IActionResult Apply(EmployeeApplyLeaveModel applyForm)
        {
            int userId = GetCurrentEmployeeId();
            applyForm.UserId = userId;
            applyForm.Reason = (applyForm.Reason ?? "").Trim();

            string? error = null;

            if (!applyForm.LeaveTypeId.HasValue || applyForm.LeaveTypeId.Value <= 0)
            {
                error = "Please Select Leave Type";
            }
            else if (!applyForm.StartDate.HasValue)
            {
                error = "Please Select Start Date";
            }
            else if (!applyForm.EndDate.HasValue)
            {
                error = "Please Select End Date";
            }
            else if (applyForm.StartDate.Value.Date > applyForm.EndDate.Value.Date)
            {
                error = "End Date Cannot Be Before Start Date";
            }
            else if (string.IsNullOrWhiteSpace(applyForm.Reason))
            {
                error = "Please Enter Reason";
            }

            if (error == null)
            {
                try
                {
                    string message = _leaveService.ApplyLeave(applyForm);

                    if (message == "Leave Applied Successfully")
                    {
                        TempData["PageMessage"] = message;
                        return RedirectToAction(nameof(Index));
                    }

                    error = message;
                }
                catch (Exception ex)
                {
                    error = "Something Went Wrong: " + ex.Message;
                }
            }

            var vm = BuildPageViewModel(userId);
            vm.ApplyForm = applyForm;
            vm.ModalError = error;
            vm.ShowModal = true;
            return View("Index", vm);
        }
    }
}