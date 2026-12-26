using System;
using System.Collections.Generic;
using System.IO;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminTimesheetService : IAdminTimesheetService
    {
        private readonly string connStr;

        public AdminTimesheetService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<AdminTimesheetProjectModel> GetProjects()
        {
            var list = new List<AdminTimesheetProjectModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Timesheet_GetProjects", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new AdminTimesheetProjectModel
                {
                    ProjectId = int.Parse(r["ProjectId"].ToString()!),
                    ProjectName = r["ProjectName"].ToString()!
                });
            }
            return list;
        }

        public List<AdminTimesheetModel> GetAdminTimesheetList()
        {
            var list = new List<AdminTimesheetModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Timesheet_GetAdminList NULL, NULL, NULL, 1, 100000", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                string pic = "";
                try
                {
                    if (r["EmployeeImage"] != DBNull.Value)
                        pic = r["EmployeeImage"].ToString() ?? "";
                }
                catch { }

                string imageUrl;
                if (string.IsNullOrWhiteSpace(pic) || pic.Contains("avatar-01.jpg", StringComparison.OrdinalIgnoreCase))
                {
                    imageUrl = "/assets/img/profiles/avatar-01.jpg";
                }
                else if (pic.StartsWith("http", StringComparison.OrdinalIgnoreCase))
                {
                    imageUrl = pic;
                }
                else
                {
                    imageUrl = "/Content/uploads/" + Path.GetFileName(pic);
                }

                list.Add(new AdminTimesheetModel
                {
                    TimesheetId = int.Parse(r["TimesheetId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    EmployeeName = r["EmployeeName"].ToString()!,
                    EmployeeImage = imageUrl,
                    CreatedAt = Convert.ToDateTime(r["CreatedAt"]),
                    ProjectName = r["ProjectName"] == DBNull.Value ? "" : (r["ProjectName"].ToString() ?? ""),
                    WorkHours = r["WorkHours"] == DBNull.Value ? 0 : decimal.Parse(r["WorkHours"].ToString()!),
                    Status = r["Status"] == DBNull.Value ? "Pending Approval" : (r["Status"].ToString() ?? "Pending Approval"),
                    ProjectId = r["ProjectId"] == DBNull.Value ? 0 : int.Parse(r["ProjectId"].ToString()!),
                    TotalRecords = r["TotalRecords"] == DBNull.Value ? 0 : int.Parse(r["TotalRecords"].ToString()!)
                });
            }
            return list;
        }

        public string ApproveSelectedTimesheets(string timesheetIds, string approvedBy)
        {
            string ids = (timesheetIds ?? "").Replace("'", "''");
            string by = (approvedBy ?? "").Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Timesheet_ApproveSelected N'{ids}', N'{by}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Timesheet Approved Successfully";
        }

        public string RejectSelectedTimesheets(string timesheetIds, string rejectedBy)
        {
            string ids = (timesheetIds ?? "").Replace("'", "''");
            string by = (rejectedBy ?? "").Replace("'", "''");
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Timesheet_RejectSelected N'{ids}', N'{by}'", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Timesheet Rejected Successfully";
        }
    }
}