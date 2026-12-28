using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminGeneratePayslipService : IAdminGeneratePayslipService
    {
        private readonly string connStr;

        public AdminGeneratePayslipService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<PayslipEmployeeOptionModel> GetEmployeesForPayslip()
        {
            var list = new List<PayslipEmployeeOptionModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Payroll_GetEmployees", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new PayslipEmployeeOptionModel
                {
                    UserId = int.Parse(r["UserId"].ToString()!),
                    EmployeeName = r["EmployeeName"].ToString()!
                });
            }
            return list;
        }

        public List<GeneratedPayslipDetailModel> GetGeneratedPayslips(int? userId, string month, int year)
        {
            var list = new List<GeneratedPayslipDetailModel>();
            string uId = userId.HasValue ? userId.Value.ToString() : "NULL";
            string m = (month ?? "").Replace("'", "''");

            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Payroll_GetGeneratedPayslips {uId}, N'{m}', {year}", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new GeneratedPayslipDetailModel
                {
                    PayslipId = r["PayslipId"] == DBNull.Value ? 0 : int.Parse(r["PayslipId"].ToString()!),
                    UserId = r["UserId"] == DBNull.Value ? 0 : int.Parse(r["UserId"].ToString()!),
                    EmployeeName = r["EmployeeName"] == DBNull.Value ? "" : (r["EmployeeName"].ToString() ?? ""),
                    Month = r["Month"] == DBNull.Value ? "" : (r["Month"].ToString() ?? ""),
                    Year = r["Year"] == DBNull.Value ? year : int.Parse(r["Year"].ToString()!),
                    GeneratedOn = r["GeneratedOn"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["GeneratedOn"]),
                    DepartmentName = r["DepartmentName"] == DBNull.Value ? "" : (r["DepartmentName"].ToString() ?? ""),
                    DesignationName = r["DesignationName"] == DBNull.Value ? "" : (r["DesignationName"].ToString() ?? ""),
                    Email = r["Email"] == DBNull.Value ? "" : (r["Email"].ToString() ?? ""),
                    TotalSalary = r["TotalSalary"] == DBNull.Value ? 0m : decimal.Parse(r["TotalSalary"].ToString()!),
                    NetSalary = r["NetSalary"] == DBNull.Value ? 0m : decimal.Parse(r["NetSalary"].ToString()!),
                    Earnings = r["Earnings"] == DBNull.Value ? "" : (r["Earnings"].ToString() ?? ""),
                    TotalEarnings = r["TotalEarnings"] == DBNull.Value ? 0m : decimal.Parse(r["TotalEarnings"].ToString()!),
                    Deductions = r["Deductions"] == DBNull.Value ? "" : (r["Deductions"].ToString() ?? ""),
                    TotalDeductions = r["TotalDeductions"] == DBNull.Value ? 0m : decimal.Parse(r["TotalDeductions"].ToString()!)
                });
            }
            return list;
        }

        private bool HasSalaryRecord(int userId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Payroll_HasSalaryRecord {userId}", conn);
            object? res = cmd.ExecuteScalar();
            return res != null && res != DBNull.Value && Convert.ToInt32(res) > 0;
        }

        private string CallGeneratePayslipSp(int userId, string month, int year, string path)
        {
            string m = (month ?? "").Replace("'", "''");
            string p = (path ?? "").Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Payroll_GeneratePayslip {userId}, N'{m}', {year}, N'{p}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Payslip Generated Successfully";
        }

        public string GeneratePayslips(int? userId, string month, int year)
        {
            if (userId.HasValue)
            {
                if (!HasSalaryRecord(userId.Value))
                    return "Salary details not found.";

                string singlePath = "/Payslips/Payslip_" + userId.Value + "_" + month + "_" + year + ".pdf";
                return CallGeneratePayslipSp(userId.Value, month, year, singlePath);
            }

            var allUserIds = new List<int>();
            using (var conn = OpenConn())
            using (var getCmd = new SqlCommand("exec dbo.sp_Payroll_GetEmployees", conn))
            using (var r = getCmd.ExecuteReader())
            {
                while (r.Read())
                {
                    allUserIds.Add(int.Parse(r["UserId"].ToString()!));
                }
            }

            if (allUserIds.Count == 0)
                return "No employees found to generate payslips.";

            int count = 0;
            int skipped = 0;
            foreach (int id in allUserIds)
            {
                if (!HasSalaryRecord(id))
                {
                    skipped++;
                    continue;
                }

                string path = "/Payslips/Payslip_" + id + "_" + month + "_" + year + ".pdf";
                CallGeneratePayslipSp(id, month, year, path);
                count++;
            }

            if (count == 0)
                return "Salary details not found.";

            return count + " Payslip(s) generated successfully for " + month + " " + year +
                (skipped > 0 ? " (" + skipped + " skipped: salary details not found)." : ".");
        }
    }
}