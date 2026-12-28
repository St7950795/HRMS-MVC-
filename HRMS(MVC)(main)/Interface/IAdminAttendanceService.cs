using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminAttendanceService
    {
        AdminAttendanceDashboardModel GetTodayDashboard();
        List<AttendanceDepartmentModel> GetDepartments();
        List<AdminAttendanceModel> GetAdminAttendanceList();
        string UpdateAttendance(AdminAttendanceModel model);
    }
}