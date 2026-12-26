using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminTimesheetService
    {
        List<AdminTimesheetProjectModel> GetProjects();
        List<AdminTimesheetModel> GetAdminTimesheetList();
        string ApproveSelectedTimesheets(string timesheetIds, string approvedBy);
        string RejectSelectedTimesheets(string timesheetIds, string rejectedBy);
    }
}