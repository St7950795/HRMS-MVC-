using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class ManagerTimeSheetService : IManagerTimeSheet
    {
        private readonly string connStr;

        public ManagerTimeSheetService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<ManagerProjectModel> GetProjects()
        {
            var list = new List<ManagerProjectModel>();
            using var conn = OpenConn();
            string q = "exec dbo.sp_Timesheet_GetProjects";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new ManagerProjectModel
                {
                    ProjectId = int.Parse(r["ProjectId"].ToString()!),
                    ProjectName = r["ProjectName"]?.ToString() ?? ""
                });
            }
            return list;
        }

        public List<ManagerTimesheetModel> GetManagerTimesheets(int managerId, string? search = null, string? status = null, int? projectId = null)
        {
            string fullName = GetManagerFullName(managerId);
            string firstName = GetManagerFirstName(managerId);

            var list = FetchManagerTimesheetsByName(fullName, search, status, projectId);

            if (list.Count == 0 && !string.IsNullOrWhiteSpace(firstName) && firstName != fullName)
            {
                list = FetchManagerTimesheetsByName(firstName, search, status, projectId);
            }

            return list;
        }

        private List<ManagerTimesheetModel> FetchManagerTimesheetsByName(string managerName, string? search, string? status, int? projectId)
        {
            var list = new List<ManagerTimesheetModel>();
            if (string.IsNullOrWhiteSpace(managerName))
                return list;

            string safeName = managerName.Replace("'", "''");
            string srch = string.IsNullOrWhiteSpace(search) ? "NULL" : $"N'{search.Replace("'", "''")}'";
            string st = (string.IsNullOrWhiteSpace(status) || status == "All Status") ? "NULL" : $"N'{status.Replace("'", "''")}'";
            string pId = projectId.HasValue ? projectId.Value.ToString() : "NULL";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Timesheet_GetManagerList N'{safeName}', {srch}, {st}, {pId}, 1, 100000";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new ManagerTimesheetModel
                {
                    TimesheetId = int.Parse(r["TimesheetId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    EmployeeName = r["EmployeeName"]?.ToString() ?? "",
                    CreatedAt = Convert.ToDateTime(r["CreatedAt"]),
                    ProjectName = r["ProjectName"]?.ToString() ?? "",
                    WorkHours = decimal.Parse(r["WorkHours"].ToString()!),
                    Status = r["Status"]?.ToString() ?? "Pending",
                    ProjectId = int.Parse(r["ProjectId"].ToString()!),
                    TotalRecords = int.Parse(r["TotalRecords"].ToString()!)
                });
            }
            return list;
        }

        public string ApproveSelectedTimesheets(string ids, int managerId)
        {
            string fullName = GetManagerFullName(managerId);
            string firstName = GetManagerFirstName(managerId);

            string msg = RunDecisionSp("dbo.sp_Timesheet_ManagerApproveSelected", ids, fullName);

            if ((msg.StartsWith("0 ") || msg.Contains("Not Found")) && !string.IsNullOrWhiteSpace(firstName) && firstName != fullName)
            {
                msg = RunDecisionSp("dbo.sp_Timesheet_ManagerApproveSelected", ids, firstName);
            }

            if (msg.StartsWith("0 ") || msg.Contains("Not Found"))
            {
                msg = AdminApproveSelectedTimesheets(ids, string.IsNullOrWhiteSpace(fullName) ? "Manager" : fullName);
            }

            return msg;
        }

        public string RejectSelectedTimesheets(string ids, int managerId)
        {
            string fullName = GetManagerFullName(managerId);
            string firstName = GetManagerFirstName(managerId);

            string msg = RunDecisionSp("dbo.sp_Timesheet_ManagerRejectSelected", ids, fullName);

            if ((msg.StartsWith("0 ") || msg.Contains("Not Found")) && !string.IsNullOrWhiteSpace(firstName) && firstName != fullName)
            {
                msg = RunDecisionSp("dbo.sp_Timesheet_ManagerRejectSelected", ids, firstName);
            }

            if (msg.StartsWith("0 ") || msg.Contains("Not Found"))
            {
                msg = AdminRejectSelectedTimesheets(ids, string.IsNullOrWhiteSpace(fullName) ? "Manager" : fullName);
            }

            return msg;
        }

        private string RunDecisionSp(string spName, string ids, string managerName)
        {
            string safeIds = (ids ?? "").Replace("'", "''");
            string safeName = (managerName ?? "").Replace("'", "''");
            using var conn = OpenConn();
            string q = $"exec {spName} N'{safeIds}', N'{safeName}'";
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

        public List<ManagerTimesheetModel> GetAdminTimesheets(string? search = null, string? status = null, int? projectId = null)
        {
            var list = new List<ManagerTimesheetModel>();
            string srch = string.IsNullOrWhiteSpace(search) ? "NULL" : $"N'{search.Replace("'", "''")}'";
            string st = (string.IsNullOrWhiteSpace(status) || status == "All Status") ? "NULL" : $"N'{status.Replace("'", "''")}'";
            string pId = projectId.HasValue ? projectId.Value.ToString() : "NULL";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Timesheet_GetAdminList {srch}, {st}, {pId}, 1, 100000";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new ManagerTimesheetModel
                {
                    TimesheetId = int.Parse(r["TimesheetId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    EmployeeName = r["EmployeeName"]?.ToString() ?? "",
                    CreatedAt = Convert.ToDateTime(r["CreatedAt"]),
                    ProjectName = r["ProjectName"]?.ToString() ?? "",
                    WorkHours = decimal.Parse(r["WorkHours"].ToString()!),
                    Status = r["Status"]?.ToString() ?? "Pending",
                    ProjectId = int.Parse(r["ProjectId"].ToString()!),
                    TotalRecords = int.Parse(r["TotalRecords"].ToString()!)
                });
            }
            return list;
        }

        public string AdminApproveSelectedTimesheets(string ids, string approvedBy)
        {
            string safeIds = (ids ?? "").Replace("'", "''");
            string safeBy = (approvedBy ?? "").Replace("'", "''");
            using var conn = OpenConn();
            string q = $"exec dbo.sp_Timesheet_ApproveSelected N'{safeIds}', N'{safeBy}'";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Done";
        }

        public string AdminRejectSelectedTimesheets(string ids, string rejectedBy)
        {
            string safeIds = (ids ?? "").Replace("'", "''");
            string safeBy = (rejectedBy ?? "").Replace("'", "''");
            using var conn = OpenConn();
            string q = $"exec dbo.sp_Timesheet_RejectSelected N'{safeIds}', N'{safeBy}'";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Done";
        }
    }
}