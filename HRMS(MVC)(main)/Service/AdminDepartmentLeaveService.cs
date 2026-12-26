using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminDepartmentLeaveService : IAdminDepartmentLeaveService
    {
        private readonly string connStr;

        public AdminDepartmentLeaveService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<AdminDepartmentLeaveModel> GetAllDepartmentLeaveDetails()
        {
            var list = new List<AdminDepartmentLeaveModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Leave_GetAllDepartmentLeaveDetails", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new AdminDepartmentLeaveModel
                {
                    DepartmentLeavesId = int.Parse(r["DepartmentLeavesId"].ToString()!),
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    DepartmentName = r["DepartmentName"].ToString()!,
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"].ToString()!,
                    LeavesCount = int.Parse(r["LeavesCount"].ToString()!),
                    Status = r["Status"] == DBNull.Value ? "Active" : (r["Status"].ToString() ?? "Active")
                });
            }
            return list;
        }

        public string DeleteDepartmentLeave(int departmentLeavesId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_DeleteDepartmentLeave {departmentLeavesId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Department Leave Deleted Successfully";
        }
    }
}