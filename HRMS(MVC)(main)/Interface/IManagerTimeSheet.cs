using System.Collections.Generic;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IManagerTimeSheet
    {
        // Manager Methods
        List<ManagerProjectModel> GetProjects();
        List<ManagerTimesheetModel> GetManagerTimesheets(int managerId, string? search = null, string? status = null, int? projectId = null);
        string ApproveSelectedTimesheets(string ids, int managerId);
        string RejectSelectedTimesheets(string ids, int managerId);

        // Admin Methods
        List<ManagerTimesheetModel> GetAdminTimesheets(string? search = null, string? status = null, int? projectId = null);
        string AdminApproveSelectedTimesheets(string ids, string approvedBy);
        string AdminRejectSelectedTimesheets(string ids, string rejectedBy);
    }
}