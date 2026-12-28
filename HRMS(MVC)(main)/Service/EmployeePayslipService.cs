using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class EmployeePayslipService : IEmployeePayslipService
    {
        private readonly string connStr;

        public EmployeePayslipService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<EmployeePayslipModel> GetEmployeePayslips(int userId)
        {
            var list = new List<EmployeePayslipModel>();
            if (userId <= 0)
                return list;

            using var conn = OpenConn();
            string q = "exec dbo.sp_Payroll_GetTransactionHistory NULL, NULL, NULL, NULL, NULL, NULL, NULL";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                int rowUserId = int.Parse(r["UserId"].ToString()!);
                if (rowUserId != userId)
                    continue;

                list.Add(new EmployeePayslipModel
                {
                    PayslipId = int.Parse(r["PayslipId"].ToString()!),
                    UserId = rowUserId,
                    Month = r["Month"]?.ToString() ?? "",
                    Year = int.Parse(r["Year"].ToString()!),
                    GeneratedOn = Convert.ToDateTime(r["GeneratedDate"]),
                    DepartmentName = r["DepartmentName"]?.ToString() ?? "",
                    DesignationName = r["DesignationName"]?.ToString() ?? ""
                });
            }
            return list;
        }
    }
}