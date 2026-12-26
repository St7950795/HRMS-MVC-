using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IManagerLeaveService
    {
        List<ManagerLeaveTypeModel> GetLeaveTypes();
        List<ManagerLeaveItemModel> GetManagerLeaveRequests(int managerId, int? leaveTypeId);
        string ApproveLeaveRequest(int leaveRequestId, int managerId);
        string RejectLeaveRequest(int leaveRequestId, int managerId);
        int GetManagerDepartmentId(int managerId);
        List<LeaveAllocationItemModel> GetDepartmentLeaveDetails(int departmentId);
        string UpdateDepartmentLeave(int departmentLeavesId, int leavesCount, string status);
        string DeleteDepartmentLeave(int departmentLeavesId);
    }
}