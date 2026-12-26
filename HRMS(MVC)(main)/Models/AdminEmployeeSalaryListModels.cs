using System;
using System.Collections.Generic;

namespace HRMS.Models
{
    public class EmployeeSalaryListItemModel
    {
        public int SalaryId { get; set; }
        public int UserId { get; set; }
        public string EmployeeCode { get; set; } = "";
        public string EmployeeName { get; set; } = "";
        public string ProfilePicture { get; set; } = "/assets/img/profiles/avatar-01.jpg";
        public string Email { get; set; } = "";
        public string PhoneNumber { get; set; } = "";
        public DateTime? DateOfJoining { get; set; }
        public decimal TotalSalary { get; set; }
        public decimal NetSalary { get; set; }
        public DateTime CreatedDate { get; set; }
    }

    public class AdminEmployeeSalaryListPageViewModel
    {
        public string? Message { get; set; }
        public List<EmployeeSalaryListItemModel> Salaries { get; set; } = new();
    }
}