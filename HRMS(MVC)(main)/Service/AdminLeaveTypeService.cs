using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminLeaveTypeService : IAdminLeaveTypeService
    {
        private readonly string connStr;

        public AdminLeaveTypeService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<AdminLeaveTypeModel> GetLeaveTypes()
        {
            var list = new List<AdminLeaveTypeModel>();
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

                list.Add(new AdminLeaveTypeModel
                {
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"].ToString()!,
                    Status = status
                });
            }
            return list;
        }

        public string AddLeaveType(string leaveType, string status)
        {
            string lt = (leaveType ?? "").Replace("'", "''");
            string st = string.IsNullOrWhiteSpace(status) ? "Active" : status.Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_AddLeaveType N'{lt}', N'{st}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Leave Type Added Successfully";
        }

        public string DeleteLeaveType(int leaveTypeId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_DeleteLeaveType {leaveTypeId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Leave Type Deleted Successfully";
        }
    }
}