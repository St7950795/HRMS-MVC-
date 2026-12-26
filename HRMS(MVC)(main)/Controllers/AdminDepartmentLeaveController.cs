using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminDepartmentLeaveController : Controller
    {
        private readonly IAdminDepartmentLeaveService _departmentLeaveService;

        public AdminDepartmentLeaveController(IAdminDepartmentLeaveService departmentLeaveService)
        {
            _departmentLeaveService = departmentLeaveService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var vm = new AdminDepartmentLeavePageViewModel
            {
                DepartmentLeaves = _departmentLeaveService.GetAllDepartmentLeaveDetails(),
                Message = TempData["Message"]?.ToString()
            };

            return View(vm);
        }

        [HttpPost]
        public IActionResult Delete(int departmentLeavesId)
        {
            TempData["Message"] = _departmentLeaveService.DeleteDepartmentLeave(departmentLeavesId);
            return RedirectToAction(nameof(Index));
        }
    }
}