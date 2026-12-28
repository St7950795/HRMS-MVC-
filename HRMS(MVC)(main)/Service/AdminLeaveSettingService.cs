using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminLeaveSettingService : IAdminLeaveSettingService
    {
        private readonly string connStr;

        public AdminLeaveSettingService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<AdminLeaveSettingModel> GetLeaveSettings()
        {
            var list = new List<AdminLeaveSettingModel>();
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

                list.Add(new AdminLeaveSettingModel
                {
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"].ToString()!,
                    Status = status
                });
            }
            return list;
        }

        public string ToggleLeaveTypeStatus(int leaveTypeId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_ToggleLeaveTypeStatus {leaveTypeId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Status Updated Successfully";
        }

        public string UpdateLeaveType(int leaveTypeId, string leaveType, string status)
        {
            string lt = (leaveType ?? "").Replace("'", "''");
            string st = string.IsNullOrWhiteSpace(status) ? "Active" : status.Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_UpdateLeaveType {leaveTypeId}, N'{lt}', N'{st}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Leave Settings Updated Successfully";
        }

        public List<LeaveSettingDepartmentModel> GetDepartments()
        {
            var list = new List<LeaveSettingDepartmentModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_GetDepartment", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new LeaveSettingDepartmentModel
                {
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    Name = r["Name"].ToString()!
                });
            }
            return list;
        }

        public string SaveCustomPolicy(int departmentId, int leaveTypeId, int leavesCount)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_AllocateDepartmentLeaves {departmentId}, {leaveTypeId}, {leavesCount}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Custom Policy Saved Successfully";
        }
    }
}