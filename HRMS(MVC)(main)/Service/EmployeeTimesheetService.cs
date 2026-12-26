using System;
using System.Collections.Generic;
using System.Globalization;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class EmployeeTimesheetService : IEmployeeTimesheetService
    {
        private readonly string connStr;

        public EmployeeTimesheetService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<TimesheetProjectModel> GetProjects()
        {
            var list = new List<TimesheetProjectModel>();
            using var conn = OpenConn();
            string q = "exec dbo.sp_Timesheet_GetProjects";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new TimesheetProjectModel
                {
                    ProjectId = int.Parse(r["ProjectId"].ToString()!),
                    ProjectName = r["ProjectName"]?.ToString() ?? ""
                });
            }
            return list;
        }

        public List<EmployeeTimesheetModel> GetTimesheetList(int userId, string? period, string? search, string? sortOrder)
        {
            var list = new List<EmployeeTimesheetModel>();
            string p = string.IsNullOrWhiteSpace(period) ? "All" : period.Replace("'", "''");
            string srch = string.IsNullOrWhiteSpace(search) ? "NULL" : $"N'{search.Trim().Replace("'", "''")}'";
            string sort = string.IsNullOrWhiteSpace(sortOrder) ? "DESC" : sortOrder.Replace("'", "''");

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_GetTimesheetList {userId}, N'{p}', {srch}, '{sort}', 1, 10000";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeTimesheetModel
                {
                    TimesheetId = int.Parse(r["TimesheetId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    ProjectId = r["ProjectId"] == DBNull.Value ? 0 : int.Parse(r["ProjectId"].ToString()!),
                    EmployeeName = r["EmployeeName"]?.ToString() ?? "",
                    ProjectName = r["ProjectName"]?.ToString() ?? "",
                    CreatedAt = Convert.ToDateTime(r["CreatedAt"]),
                    WorkHours = r["WorkHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["WorkHours"]),
                    Status = r["Status"] == DBNull.Value ? "Draft" : r["Status"].ToString()!,
                    TotalRecords = r["TotalRecords"] == DBNull.Value ? 0 : Convert.ToInt32(r["TotalRecords"])
                });
            }
            return list;
        }

        public string AddTimesheet(int userId, int projectId, DateTime workDate, decimal workHours)
        {
            string dt = workDate.ToString("yyyy-MM-dd");
            string hrs = workHours.ToString(CultureInfo.InvariantCulture);

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_AddTimesheet {userId}, {projectId}, '{dt}', {hrs}";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Timesheet added.";
        }

        public string SendForApproval(int userId, string timesheetIds)
        {
            string ids = (timesheetIds ?? "").Replace("'", "''");

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_SendTimesheetForApproval {userId}, N'{ids}'";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Sent for approval.";
        }

        public List<EmployeeTimesheetModel> GetTimesheetExport(int userId, string? period, string? search)
        {
            var list = new List<EmployeeTimesheetModel>();
            string p = string.IsNullOrWhiteSpace(period) ? "All" : period.Replace("'", "''");
            string srch = string.IsNullOrWhiteSpace(search) ? "NULL" : $"N'{search.Trim().Replace("'", "''")}'";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_GetTimesheetExport {userId}, N'{p}', {srch}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeTimesheetModel
                {
                    TimesheetId = int.Parse(r["TimesheetId"].ToString()!),
                    EmployeeName = r["EmployeeName"]?.ToString() ?? "",
                    ProjectName = r["ProjectName"]?.ToString() ?? "",
                    CreatedAt = Convert.ToDateTime(r["CreatedAt"]),
                    WorkHours = r["WorkHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["WorkHours"]),
                    Status = r["Status"] == DBNull.Value ? "Draft" : r["Status"].ToString()!
                });
            }
            return list;
        }
    }
}