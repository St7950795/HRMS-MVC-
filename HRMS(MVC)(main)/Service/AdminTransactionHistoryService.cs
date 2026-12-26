using System;
using System.Collections.Generic;
using System.IO;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminTransactionHistoryService : IAdminTransactionHistoryService
    {
        private readonly string connStr;

        public AdminTransactionHistoryService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<string> GetDistinctDepartments()
        {
            var list = new List<string>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Payroll_GetTransactionFilters", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                string dept = r["DepartmentName"] == DBNull.Value ? "" : (r["DepartmentName"].ToString() ?? "").Trim();
                if (!string.IsNullOrWhiteSpace(dept))
                {
                    list.Add(dept);
                }
            }
            return list;
        }

        public List<string> GetDistinctDesignations()
        {
            var list = new List<string>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Payroll_GetTransactionFilters", conn);
            using var r = cmd.ExecuteReader();
            if (r.NextResult())
            {
                while (r.Read())
                {
                    string desig = r["DesignationName"] == DBNull.Value ? "" : (r["DesignationName"].ToString() ?? "").Trim();
                    if (!string.IsNullOrWhiteSpace(desig))
                    {
                        list.Add(desig);
                    }
                }
            }
            return list;
        }

        public List<PayslipTransactionItemModel> GetPayslipTransactions(string? month, int? year, string? department, string? designation)
        {
            var list = new List<PayslipTransactionItemModel>();
            string m = string.IsNullOrWhiteSpace(month) ? "NULL" : "N'" + month.Trim().Replace("'", "''") + "'";
            string y = year.HasValue ? year.Value.ToString() : "NULL";
            string dept = string.IsNullOrWhiteSpace(department) ? "NULL" : "N'" + department.Trim().Replace("'", "''") + "'";
            string desig = string.IsNullOrWhiteSpace(designation) ? "NULL" : "N'" + designation.Trim().Replace("'", "''") + "'";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Payroll_GetTransactionHistory {m}, {y}, {dept}, {desig}, NULL, NULL, NULL";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                string rowMonth = r["Month"] == DBNull.Value ? "" : (r["Month"].ToString() ?? "");
                int rowYear = r["Year"] == DBNull.Value ? 0 : int.Parse(r["Year"].ToString()!);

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

                list.Add(new PayslipTransactionItemModel
                {
                    PayslipId = int.Parse(r["PayslipId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    EmployeeName = r["EmployeeName"] == DBNull.Value ? "" : (r["EmployeeName"].ToString() ?? ""),
                    DesignationName = r["DesignationName"] == DBNull.Value ? "" : (r["DesignationName"].ToString() ?? ""),
                    ProfilePicture = imageUrl,
                    Email = r["Email"] == DBNull.Value ? "" : (r["Email"].ToString() ?? ""),
                    PhoneNumber = r["PhoneNumber"] == DBNull.Value ? "" : (r["PhoneNumber"].ToString() ?? ""),
                    DepartmentName = r["DepartmentName"] == DBNull.Value ? "" : (r["DepartmentName"].ToString() ?? ""),
                    GeneratedDate = r["GeneratedDate"] == DBNull.Value ? DateTime.Now : Convert.ToDateTime(r["GeneratedDate"]),
                    Month = rowMonth,
                    Year = rowYear,
                    MonthYearDisplay = rowMonth + " / " + rowYear,
                    TotalSalary = r["TotalSalary"] == DBNull.Value ? 0m : decimal.Parse(r["TotalSalary"].ToString()!),
                    NetSalary = r["NetSalary"] == DBNull.Value ? 0m : decimal.Parse(r["NetSalary"].ToString()!),
                    PayslipPath = r["PayslipPath"] == DBNull.Value ? "" : (r["PayslipPath"].ToString() ?? "")
                });
            }
            return list;
        }

        public string DeletePayslipTransaction(int payslipId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Payroll_DeleteTransaction {payslipId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Payslip deleted successfully.";
        }
    }
}