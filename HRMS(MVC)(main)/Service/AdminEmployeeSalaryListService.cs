using System;
using System.Collections.Generic;
using System.IO;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminEmployeeSalaryListService : IAdminEmployeeSalaryListService
    {
        private readonly string connStr;

        public AdminEmployeeSalaryListService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<EmployeeSalaryListItemModel> GetEmployeeSalaries(DateTime? startDate, DateTime? endDate, string? search)
        {
            var list = new List<EmployeeSalaryListItemModel>();
            string sDate = startDate.HasValue ? "'" + startDate.Value.ToString("yyyy-MM-dd") + "'" : "NULL";
            string eDate = endDate.HasValue ? "'" + endDate.Value.ToString("yyyy-MM-dd") + "'" : "NULL";
            string sText = string.IsNullOrWhiteSpace(search) ? "NULL" : "N'" + search.Trim().Replace("'", "''") + "'";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Payroll_GetEmployeeSalaryList {sDate}, {eDate}, {sText}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                int userId = int.Parse(r["UserId"].ToString()!);
                string pic = "";
                try
                {
                    if (r["ProfilePicture"] != DBNull.Value)
                        pic = r["ProfilePicture"].ToString() ?? "";
                }
                catch { }

                string imageUrl;
                if (string.IsNullOrWhiteSpace(pic) || pic.Contains("avatar-01.jpg", StringComparison.OrdinalIgnoreCase))
                {
                    imageUrl = "/assets/img/profiles/avatar-01.jpg";
                }
                else if (pic.StartsWith("http", StringComparison.OrdinalIgnoreCase))
                {
                    imageUrl = pic;
                }
                else
                {
                    imageUrl = "/Content/uploads/" + Path.GetFileName(pic);
                }

                list.Add(new EmployeeSalaryListItemModel
                {
                    SalaryId = int.Parse(r["SalaryId"].ToString()!),
                    UserId = userId,
                    EmployeeCode = r["EmployeeCode"] == DBNull.Value
                        ? "Emp-" + userId
                        : (r["EmployeeCode"].ToString() ?? ("Emp-" + userId)).Replace("Emp ", "Emp-"),
                    EmployeeName = r["EmployeeName"] == DBNull.Value ? "" : (r["EmployeeName"].ToString() ?? ""),
                    ProfilePicture = imageUrl,
                    Email = r["Email"] == DBNull.Value ? "" : (r["Email"].ToString() ?? ""),
                    PhoneNumber = r["PhoneNumber"] == DBNull.Value ? "" : (r["PhoneNumber"].ToString() ?? ""),
                    DateOfJoining = r["DateOfJoining"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["DateOfJoining"]),
                    TotalSalary = r["TotalSalary"] == DBNull.Value ? 0m : decimal.Parse(r["TotalSalary"].ToString()!),
                    NetSalary = r["NetSalary"] == DBNull.Value ? 0m : decimal.Parse(r["NetSalary"].ToString()!),
                    CreatedDate = r["CreatedDate"] == DBNull.Value ? DateTime.Now : Convert.ToDateTime(r["CreatedDate"])
                });
            }
            return list;
        }

        public string DeleteEmployeeSalary(int salaryId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Payroll_DeleteEmployeeSalary {salaryId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Employee Salary Deleted Successfully";
        }

        public string GeneratePayslipForUser(int userId, string month, int year, string payslipPath)
        {
            string m = (month ?? "").Replace("'", "''");
            string p = (payslipPath ?? "").Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Payroll_GeneratePayslip {userId}, N'{m}', {year}, N'{p}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Payslip Generated Successfully";
        }
    }
}