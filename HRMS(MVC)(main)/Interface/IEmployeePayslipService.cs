using System.Collections.Generic;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IEmployeePayslipService
    {
        List<EmployeePayslipModel> GetEmployeePayslips(int userId);
    }
}