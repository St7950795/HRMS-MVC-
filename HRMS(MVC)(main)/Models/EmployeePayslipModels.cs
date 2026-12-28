using System;
using System.Collections.Generic;

namespace HRMS_MVC__main_.Models
{
    public class EmployeePayslipModel
    {
        public int PayslipId { get; set; }
        public int UserId { get; set; }
        public string Month { get; set; } = "";
        public int Year { get; set; }
        public DateTime GeneratedOn { get; set; }
        public string DepartmentName { get; set; } = "";
        public string DesignationName { get; set; } = "";
    }

    public class EmployeePayslipPageViewModel
    {
        public string SelectedMonth { get; set; } = "";
        public int? SelectedYear { get; set; }
        public List<int> Years { get; set; } = new();
        public List<EmployeePayslipModel> Payslips { get; set; } = new();
    }
}