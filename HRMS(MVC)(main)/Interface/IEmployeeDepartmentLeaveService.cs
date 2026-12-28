using System.Collections.Generic;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IEmployeeDepartmentLeaveService
    {
        List<EmployeeDepartmentLeaveModel> GetDepartmentLeaveDetails(int userId);
        string DeleteDepartmentLeave(int departmentLeavesId);
    }
}