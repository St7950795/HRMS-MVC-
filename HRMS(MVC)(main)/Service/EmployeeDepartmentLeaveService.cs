using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class EmployeeDepartmentLeaveService : IEmployeeDepartmentLeaveService
    {
        private readonly string connStr;

        public EmployeeDepartmentLeaveService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<EmployeeDepartmentLeaveModel> GetDepartmentLeaveDetails(int userId)
        {
            var list = new List<EmployeeDepartmentLeaveModel>();
            string uId = userId > 0 ? userId.ToString() : "NULL";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_GetDepartmentLeaveDetails {uId}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeDepartmentLeaveModel
                {
                    DepartmentLeavesId = int.Parse(r["DepartmentLeavesId"].ToString()!),
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    DepartmentName = r["DepartmentName"]?.ToString() ?? "",
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"]?.ToString() ?? "",
                    LeavesCount = int.Parse(r["LeavesCount"].ToString()!),
                    Status = r["Status"]?.ToString() ?? "Active"
                });
            }
            return list;
        }

        public string DeleteDepartmentLeave(int departmentLeavesId)
        {
            using var conn = OpenConn();
            string q = $"exec dbo.sp_Leave_DeleteDepartmentLeave {departmentLeavesId}";
            using var cmd = new SqlCommand(q, conn);
            object? res = cmd.ExecuteScalar();
            return (res != null && res != DBNull.Value)
                ? res.ToString()!
                : "Unable To Delete Department Leave";
        }
    }
}