using System;
using System.Collections.Generic;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class EmployeeAttendanceService : IEmployeeAttendanceService
    {
        private readonly string connStr;

        public EmployeeAttendanceService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public EmployeeAttendanceSummaryModel GetEmployeeSummary(int userId)
        {
            var summary = new EmployeeAttendanceSummaryModel
            {
                EmployeeName = "Employee",
                TargetDailyHours = 9m,
                TargetWeeklyHours = 40m,
                TargetMonthlyHours = 160m,
                TargetOvertimeHours = 28m,
                TodayStatus = "Not Checked In"
            };

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_GetAttendanceSummary {userId}";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            if (r.Read())
            {
                summary.EmployeeName = r["EmployeeName"] == DBNull.Value ? "Employee" : r["EmployeeName"].ToString()!;
                summary.TodayProductionHours = r["TodayProductionHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["TodayProductionHours"]);
                summary.TargetDailyHours = r["TargetDailyHours"] == DBNull.Value ? 9m : Convert.ToDecimal(r["TargetDailyHours"]);
                summary.WeekHours = r["WeekHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["WeekHours"]);
                summary.TargetWeeklyHours = r["TargetWeeklyHours"] == DBNull.Value ? 40m : Convert.ToDecimal(r["TargetWeeklyHours"]);
                summary.MonthHours = r["MonthHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["MonthHours"]);
                summary.TargetMonthlyHours = r["TargetMonthlyHours"] == DBNull.Value ? 160m : Convert.ToDecimal(r["TargetMonthlyHours"]);
                summary.MonthOvertimeHours = r["MonthOvertimeHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["MonthOvertimeHours"]);
                summary.TargetOvertimeHours = r["TargetOvertimeHours"] == DBNull.Value ? 28m : Convert.ToDecimal(r["TargetOvertimeHours"]);
                summary.TotalWorkingHours = r["TotalWorkingHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["TotalWorkingHours"]);
                summary.BreakHours = r["BreakHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["BreakHours"]);
                summary.OvertimeHours = r["OvertimeHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["OvertimeHours"]);
                summary.CheckInTime = r["CheckInTime"] == DBNull.Value ? null : Convert.ToDateTime(r["CheckInTime"]);
                summary.LunchInTime = r["LunchInTime"] == DBNull.Value ? null : Convert.ToDateTime(r["LunchInTime"]);
                summary.LunchOutTime = r["LunchOutTime"] == DBNull.Value ? null : Convert.ToDateTime(r["LunchOutTime"]);
                summary.CheckOutTime = r["CheckOutTime"] == DBNull.Value ? null : Convert.ToDateTime(r["CheckOutTime"]);
                summary.TodayStatus = r["TodayStatus"] == DBNull.Value ? "Not Checked In" : r["TodayStatus"].ToString()!;
            }
            return summary;
        }

        public List<EmployeeAttendanceModel> GetAttendanceHistory(
            int userId,
            DateTime? startDate,
            DateTime? endDate,
            string? status,
            string? search,
            string? sortOrder)
        {
            var list = new List<EmployeeAttendanceModel>();
            string sDate = startDate.HasValue ? $"'{startDate.Value:yyyy-MM-dd}'" : "NULL";
            string eDate = endDate.HasValue ? $"'{endDate.Value:yyyy-MM-dd}'" : "NULL";
            string st = (string.IsNullOrWhiteSpace(status) || status == "All") ? "NULL" : $"N'{status.Replace("'", "''")}'";
            string srch = string.IsNullOrWhiteSpace(search) ? "NULL" : $"N'{search.Replace("'", "''")}'";
            string sort = string.IsNullOrWhiteSpace(sortOrder) ? "'DESC'" : $"'{sortOrder.Replace("'", "''")}'";

            using var conn = OpenConn();
            string q = $"exec dbo.sp_Employee_GetAttendanceHistory {userId}, {sDate}, {eDate}, {st}, {srch}, {sort}, 1, 10000";
            using var cmd = new SqlCommand(q, conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new EmployeeAttendanceModel
                {
                    AttendanceId = int.Parse(r["AttendanceId"].ToString()!),
                    UserId = userId,
                    Date = Convert.ToDateTime(r["Date"]),
                    CheckIn = r["CheckIn"] == DBNull.Value ? null : Convert.ToDateTime(r["CheckIn"]),
                    CheckOut = r["CheckOut"] == DBNull.Value ? null : Convert.ToDateTime(r["CheckOut"]),
                    Status = r["Status"] == DBNull.Value ? "Absent" : r["Status"].ToString()!,
                    BreakHours = r["BreakHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["BreakHours"]),
                    Late = r["Late"] == DBNull.Value ? 0 : Convert.ToInt32(r["Late"]),
                    ProductionHours = r["ProductionHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["ProductionHours"]),
                    WorkingHours = r["WorkingHours"] == DBNull.Value ? 0m : Convert.ToDecimal(r["WorkingHours"]),
                    TotalRecords = r["TotalRecords"] == DBNull.Value ? 0 : Convert.ToInt32(r["TotalRecords"])
                });
            }
            return list;
        }

        public string CheckIn(int userId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Employee_CheckIn {userId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Check-In processed.";
        }

        public string PunchLunch(int userId, bool lunchOut)
        {
            int flag = lunchOut ? 1 : 0;
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Employee_PunchLunch {userId}, {flag}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? (lunchOut ? "Lunch Out processed." : "Lunch In processed.");
        }

        public string CheckOut(int userId)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_Employee_CheckOut {userId}", conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Check-Out processed.";
        }
    }
}