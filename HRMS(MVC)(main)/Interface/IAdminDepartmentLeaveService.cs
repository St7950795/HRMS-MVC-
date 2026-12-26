using System.Collections.Generic;
using HRMS.Models;

namespace HRMS.Interface
{
    public interface IAdminDepartmentLeaveService
    {
        List<AdminDepartmentLeaveModel> GetAllDepartmentLeaveDetails();
        string DeleteDepartmentLeave(int departmentLeavesId);
    }
}