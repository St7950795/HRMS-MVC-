using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminAllocateLeaveService
    {
        List<DepartmentDropdownModel> GetDepartments();
        List<LeaveTypeDropdownModel> GetLeaveTypes();
        string AllocateDepartmentLeave(AdminAllocateLeaveModel model);
    }
}