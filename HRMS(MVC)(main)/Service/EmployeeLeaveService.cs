using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class EmployeeLeaveService : IEmployeeLeaveService
    {
        private readonly string connStr;

        public EmployeeLeaveService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public List<EmployeeLeaveSummaryModel> GetLeaveSummary(int userId)
        {
            var list = new List<EmployeeLeaveSummaryModel>();
            using var conn = OpenConn();
            string q = $"exec dbo.sp_EmployeeLeave_GetSummary {userId}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeLeaveSummaryModel
                {
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"]?.ToString() ?? "",
                    TotalLeaves = int.Parse(r["TotalLeaves"].ToString()!),
                    UsedLeaves = int.Parse(r["UsedLeaves"].ToString()!),
                    RemainingLeaves = int.Parse(r["RemainingLeaves"].ToString()!)
                });
            }
            return list;
        }

        public List<EmployeeLeaveModel> GetLeaveRequests(int userId)
        {
            var list = new List<EmployeeLeaveModel>();
            using var conn = OpenConn();
            string q = $"exec dbo.sp_EmployeeLeave_GetRequests {userId}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeLeaveModel
                {
                    LeaveRequestId = int.Parse(r["LeaveRequestId"].ToString()!),
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"]?.ToString() ?? "",
                    StartDate = Convert.ToDateTime(r["StartDate"]),
                    EndDate = Convert.ToDateTime(r["EndDate"]),
                    Reason = r["Reason"]?.ToString() ?? "",
                    NumberOfDays = int.Parse(r["NumberOfDays"].ToString()!),
                    Status = r["Status"]?.ToString() ?? "Pending"
                });
            }
            return list;
        }

        public List<EmployeeLeaveTypeModel> GetLeaveTypes(int userId)
        {
            var list = new List<EmployeeLeaveTypeModel>();
            using var conn = OpenConn();
            string q = $"exec dbo.sp_EmployeeLeave_GetTypes {userId}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeLeaveTypeModel
                {
                    LeaveTypeId = int.Parse(r["LeaveTypeId"].ToString()!),
                    LeaveType = r["LeaveType"]?.ToString() ?? ""
                });
            }
            return list;
        }

        public string ApplyLeave(EmployeeApplyLeaveModel model)
        {
            string sDate = model.StartDate!.Value.ToString("yyyy-MM-dd");
            string eDate = model.EndDate!.Value.ToString("yyyy-MM-dd");
            string reason = (model.Reason ?? "").Replace("'", "''");

            using var conn = OpenConn();
            string q = $"exec dbo.sp_EmployeeLeave_Apply {model.UserId}, {model.LeaveTypeId!.Value}, '{sDate}', '{eDate}', N'{reason}'";
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Unable To Apply Leave";
        }
    }
}