using System;
using System.Net;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Employee")]
    public class EmployeeDepartmentLeaveController : Controller
    {
        private readonly IEmployeeDepartmentLeaveService _deptLeaveService;

        public EmployeeDepartmentLeaveController(IEmployeeDepartmentLeaveService deptLeaveService)
        {
            _deptLeaveService = deptLeaveService;
        }

        private int GetCurrentEmployeeId()
        {
            var idStr = User.FindFirstValue(ClaimTypes.NameIdentifier);
            return int.TryParse(idStr, out var id) ? id : 0;
        }

        [HttpGet]
        public IActionResult Index()
        {
            int userId = GetCurrentEmployeeId();
            var list = _deptLeaveService.GetDepartmentLeaveDetails(userId);

            var vm = new EmployeeDepartmentLeavePageViewModel
            {
                Items = list,
                Message = TempData["Message"]?.ToString(),
                IsSuccess = TempData["IsSuccess"] is bool ok && ok
            };

            if (string.IsNullOrWhiteSpace(vm.Message) && list.Count == 0)
            {
                vm.Message = "No Department Leave Records Found.";
                vm.IsSuccess = false;
            }

            return View(vm);
        }

        [HttpPost]
        public IActionResult Delete(int departmentLeavesId)
        {
            string message = _deptLeaveService.DeleteDepartmentLeave(departmentLeavesId);
            bool isSuccess = message.IndexOf("Successfully", StringComparison.OrdinalIgnoreCase) >= 0;

            TempData["Message"] = message;
            TempData["IsSuccess"] = isSuccess;
            return RedirectToAction(nameof(Index));
        }

        [HttpGet]
        public IActionResult ExportCsv()
        {
            int userId = GetCurrentEmployeeId();
            var list = _deptLeaveService.GetDepartmentLeaveDetails(userId);

            var sb = new StringBuilder();
            sb.AppendLine("Department Name,Leave Type,No. of Leaves,Status");

            foreach (var item in list)
            {
                sb.AppendLine(string.Format(
                    "\"{0}\",\"{1}\",{2},\"{3}\"",
                    item.DepartmentName,
                    item.LeaveType,
                    item.LeavesCount,
                    item.Status));
            }

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "text/csv", "DepartmentLeaveDetails.csv");
        }

        [HttpGet]
        public IActionResult ExportExcel()
        {
            int userId = GetCurrentEmployeeId();
            var list = _deptLeaveService.GetDepartmentLeaveDetails(userId);

            var sb = new StringBuilder();
            sb.Append("<table border='1'>");
            sb.Append("<tr><th>Department Name</th><th>Leave Type</th><th>No. of Leaves</th><th>Status</th></tr>");

            foreach (var item in list)
            {
                sb.AppendFormat(
                    "<tr><td>{0}</td><td>{1}</td><td>{2}</td><td>{3}</td></tr>",
                    WebUtility.HtmlEncode(item.DepartmentName),
                    WebUtility.HtmlEncode(item.LeaveType),
                    item.LeavesCount,
                    WebUtility.HtmlEncode(item.Status));
            }

            sb.Append("</table>");

            byte[] bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "application/vnd.ms-excel", "DepartmentLeaveDetails.xls");
        }
    }
}