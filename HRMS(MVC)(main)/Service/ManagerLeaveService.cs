using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class ManagerLeaveService : IManagerLeaveService
    {
        private readonly string connStr;

        public ManagerLeaveService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<ManagerLeaveTypeModel> GetLeaveTypes()
        {
            var list = new List<ManagerLeaveTypeModel>();
            using var conn = OpenConn();
            string q = "exec sp_Leave_GetLeaveTypes";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new ManagerLeaveTypeModel
                {
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"].ToString()!
                });
            }
            return list;
        }

        public List<ManagerLeaveItemModel> GetManagerLeaveRequests(int managerId, int? leaveTypeId)
        {
            string fullName = GetManagerFullName(managerId);
            string firstName = GetManagerFirstName(managerId);

           
            var list = FetchLeaveRequestsByName(fullName, leaveTypeId);

            
            if (list.Count == 0 && !string.IsNullOrWhiteSpace(firstName) && firstName != fullName)
            {
                list = FetchLeaveRequestsByName(firstName, leaveTypeId);
            }

            return list;
        }

        private List<ManagerLeaveItemModel> FetchLeaveRequestsByName(string managerName, int? leaveTypeId)
        {
            var list = new List<ManagerLeaveItemModel>();
            if (string.IsNullOrWhiteSpace(managerName))
                return list;

            string typeSql = leaveTypeId.HasValue ? leaveTypeId.Value.ToString() : "NULL";
            string safeName = managerName.Replace("'", "''");

            using var conn = OpenConn();
            string q = $"exec sp_Leave_GetManagerLeaveRequests N'{safeName}', {typeSql}, NULL, NULL, NULL, 'DESC', 1, 100";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new ManagerLeaveItemModel
                {
                    LeaveRequestId = int.Parse(r["LeaveRequestId"].ToString()!),
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    LeaveType = r["LeaveType"].ToString()!,
                    EmployeeName = r["EmployeeName"].ToString()!,
                    ApprovedBy = r["ApprovedBy"]?.ToString() ?? "",
                    StartDate = Convert.ToDateTime(r["StartDate"]),
                    EndDate = Convert.ToDateTime(r["EndDate"]),
                    Reason = r["Reason"]?.ToString() ?? "",
                    NumberOfDays = int.Parse(r["NumberOfDays"].ToString()!),
                    Status = r["Status"]?.ToString() ?? "Pending"
                });
            }
            return list;
        }

        public string ApproveLeaveRequest(int leaveRequestId, int managerId)
        {
            string fullName = GetManagerFullName(managerId);
            string firstName = GetManagerFirstName(managerId);

            string msg = RunDecisionSp("sp_Leave_ApproveRequest", leaveRequestId, fullName);

            if (msg.Contains("Not Found") && !string.IsNullOrWhiteSpace(firstName) && firstName != fullName)
            {
                msg = RunDecisionSp("sp_Leave_ApproveRequest", leaveRequestId, firstName);
            }

            return msg;
        }

        public string RejectLeaveRequest(int leaveRequestId, int managerId)
        {
            string fullName = GetManagerFullName(managerId);
            string firstName = GetManagerFirstName(managerId);

            string msg = RunDecisionSp("sp_Leave_RejectRequest", leaveRequestId, fullName);

            if (msg.Contains("Not Found") && !string.IsNullOrWhiteSpace(firstName) && firstName != fullName)
            {
                msg = RunDecisionSp("sp_Leave_RejectRequest", leaveRequestId, firstName);
            }

            return msg;
        }

        private string RunDecisionSp(string spName, int leaveRequestId, string managerName)
        {
            string safeName = managerName.Replace("'", "''");
            using var conn = OpenConn();
            string q = $"exec {spName} {leaveRequestId}, N'{safeName}'";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Done";
        }

        private string GetManagerFullName(int managerId)
        {
            using var conn = OpenConn();
            string q = $"select LTRIM(RTRIM(ISNULL(FirstName, '') + ' ' + ISNULL(LastName, ''))) from [User] where UserId = {managerId}";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString()?.Trim() ?? "";
        }

        private string GetManagerFirstName(int managerId)
        {
            using var conn = OpenConn();
            string q = $"select LTRIM(RTRIM(ISNULL(FirstName, ''))) from [User] where UserId = {managerId}";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString()?.Trim() ?? "";
        }

        public int GetManagerDepartmentId(int managerId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"select ISNULL(DepartmentId, 0) from [User] where UserId = {managerId}", conn);
            var res = cmd.ExecuteScalar();
            return res != null && int.TryParse(res.ToString(), out int id) ? id : 0;
        }

        public List<LeaveAllocationItemModel> GetDepartmentLeaveDetails(int departmentId)
        {
            var list = new List<LeaveAllocationItemModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_GetDepartmentLeaveDetails {departmentId}, NULL", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new LeaveAllocationItemModel
                {
                    DepartmentLeavesId = int.Parse(r["DepartmentLeavesId"].ToString()!),
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    DepartmentName = r["DepartmentName"].ToString()!,
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"].ToString()!,
                    LeavesCount = int.Parse(r["LeavesCount"].ToString()!),
                    Status = r["Status"]?.ToString() ?? "Active"
                });
            }
            return list;
        }

        public string UpdateDepartmentLeave(int departmentLeavesId, int leavesCount, string status)
        {
            string safeStatus = (status ?? "Active").Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_UpdateDepartmentLeave {departmentLeavesId}, {leavesCount}, N'{safeStatus}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Updated";
        }

        public string DeleteDepartmentLeave(int departmentLeavesId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Leave_DeleteDepartmentLeave {departmentLeavesId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Deleted";
        }
    }
}