using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminAllocateLeaveService : IAdminAllocateLeaveService
    {
        private readonly string connStr;

        public AdminAllocateLeaveService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<DepartmentDropdownModel> GetDepartments()
        {
            var list = new List<DepartmentDropdownModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_GetDepartment", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new DepartmentDropdownModel
                {
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    Name = r["Name"].ToString()!
                });
            }
            return list;
        }

        public List<LeaveTypeDropdownModel> GetLeaveTypes()
        {
            var list = new List<LeaveTypeDropdownModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Leave_GetLeaveTypes", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                string status = "Active";
                try
                {
                    if (r["Status"] != DBNull.Value)
                        status = r["Status"].ToString() ?? "Active";
                }
                catch { }

                if (status.Equals("Active", StringComparison.OrdinalIgnoreCase))
                {
                    list.Add(new LeaveTypeDropdownModel
                    {
                        LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                        LeaveType = r["LeaveType"].ToString()!
                    });
                }
            }
            return list;
        }

        public string AllocateDepartmentLeave(AdminAllocateLeaveModel model)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_AllocateDepartmentLeaves {model.DepartmentId}, {model.LeaveTypeId}, {model.LeavesCount}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Department Leave Allocated Successfully";
        }
    }
}