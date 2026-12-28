using System;
using System.Collections.Generic;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IEmployeeAttendanceService
    {
        EmployeeAttendanceSummaryModel GetEmployeeSummary(int userId);

        List<EmployeeAttendanceModel> GetAttendanceHistory(
            int userId,
            DateTime? startDate,
            DateTime? endDate,
            string? status,
            string? search,
            string? sortOrder);

        string CheckIn(int userId);

        string CheckOut(int userId);

        string PunchLunch(int userId, bool lunchOut);
    }
}