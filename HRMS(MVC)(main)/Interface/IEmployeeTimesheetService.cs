using System;
using System.Collections.Generic;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IEmployeeTimesheetService
    {
        List<TimesheetProjectModel> GetProjects();

        List<EmployeeTimesheetModel> GetTimesheetList(
            int userId,
            string? period,
            string? search,
            string? sortOrder);

        string AddTimesheet(
            int userId,
            int projectId,
            DateTime workDate,
            decimal workHours);

        string SendForApproval(
            int userId,
            string timesheetIds);

        List<EmployeeTimesheetModel> GetTimesheetExport(
            int userId,
            string? period,
            string? search);
    }
}