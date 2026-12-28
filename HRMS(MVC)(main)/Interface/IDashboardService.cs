#nullable disable
using System;
using HRMS_MVC__main_.Models;
namespace HRMS_MVC__main_.Interface
{
    public interface IDashboardService
    {
        Dashboard Load(Account account, int year);
        System.Collections.Generic.IList<DepartmentRow> ListDepartments(Account account);
        string AddDepartment(Account account, string name);
        Profile FindProfile(Account account, int profileId);
        ProjectRow FindProject(Account account, int projectId);
        string AddProject(Account account, DashboardProjectForm form);
        string RequestLeave(Account account, LeaveForm form);
        string DecideLeave(Account account, int leaveId, bool approve);
        string RecordAttendance(Account account, DateTime now, bool checkOut);
        string CompleteTask(Account account, int taskId);
    }
}
