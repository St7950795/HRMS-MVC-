using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminLeaveTypeService
    {
        List<AdminLeaveTypeModel> GetLeaveTypes();
        string AddLeaveType(string leaveType, string status);
        string DeleteLeaveType(int leaveTypeId);
    }
}