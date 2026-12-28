using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminLeaveSettingService
    {
        List<AdminLeaveSettingModel> GetLeaveSettings();
        string ToggleLeaveTypeStatus(int leaveTypeId);
        string UpdateLeaveType(int leaveTypeId, string leaveType, string status);
        List<LeaveSettingDepartmentModel> GetDepartments();
        string SaveCustomPolicy(int departmentId, int leaveTypeId, int leavesCount);
    }
}