using System.Collections.Generic;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IEmployeeLeaveService
    {
        // Summary Cards
        List<EmployeeLeaveSummaryModel> GetLeaveSummary(int userId);

        // Leave Requests
        List<EmployeeLeaveModel> GetLeaveRequests(int userId);

        // Leave Type Dropdown
        List<EmployeeLeaveTypeModel> GetLeaveTypes(int userId);

        // Apply Leave
        string ApplyLeave(EmployeeApplyLeaveModel model);
    }
}