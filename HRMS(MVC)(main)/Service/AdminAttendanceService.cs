using System;
using System.Collections.Generic;
using System.Globalization;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class AdminAttendanceService : IAdminAttendanceService
    {
        private readonly string connStr;

        public AdminAttendanceService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        public AdminAttendanceDashboardModel GetTodayDashboard()
        {
            var summary = new AdminAttendanceDashboardModel();
            using var conn = OpenConn();

            using (var empCmd = new SqlCommand("exec dbo.sp_Attendance_GetTotalUsersCount", conn))
            {
                object? totalObj = empCmd.ExecuteScalar();
                summary.TotalRecords = (totalObj == null || totalObj == DBNull.Value) ? 0 : Convert.ToInt32(totalObj);
            }

            using (var cmd = new SqlCommand("exec dbo.sp_GetAdmin_Dashboard", conn))
            using (var r = cmd.ExecuteReader())
            {
                if (r.Read())
                {
                    summary.PresentDays = r["PresentDays"] == DBNull.Value ? 0 : int.Parse(r["PresentDays"].ToString()!);
                    summary.AbsentDays = r["AbsentDays"] == DBNull.Value ? 0 : int.Parse(r["AbsentDays"].ToString()!);
                    summary.HalfDays = r["HalfDays"] == DBNull.Value ? 0 : int.Parse(r["HalfDays"].ToString()!);
                    summary.LateCount = r["Late"] == DBNull.Value ? 0 : int.Parse(r["Late"].ToString()!);
                }
            }

            return summary;
        }

        public List<AttendanceDepartmentModel> GetDepartments()
        {
            var list = new List<AttendanceDepartmentModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_GetDepartment", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new AttendanceDepartmentModel
                {
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    Name = r["Name"].ToString()!
                });
            }
            return list;
        }

        public List<AdminAttendanceModel> GetAdminAttendanceList()
        {
            var list = new List<AdminAttendanceModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Attendance_GetAdminList NULL, NULL, NULL, NULL, NULL", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                string pic = "";
                try
                {
                    if (r["ProfilePicture"] != DBNull.Value)
                        pic = r["ProfilePicture"].ToString() ?? "";
                }
                catch { }

                if (string.IsNullOrWhiteSpace(pic))
                {
                    pic = "/assets/img/profiles/avatar-01.jpg";
                }
                else if (pic.StartsWith("~/"))
                {
                    pic = "/" + pic.Substring(2);
                }
                else if (pic.StartsWith("../"))
                {
                    pic = "/" + pic.Substring(3);
                }
                else if (!pic.StartsWith("/") && !pic.StartsWith("http", StringComparison.OrdinalIgnoreCase))
                {
                    pic = "/" + pic;
                }

                list.Add(new AdminAttendanceModel
                {
                    AttendanceId = int.Parse(r["AttendanceId"].ToString()!),
                    UserId = int.Parse(r["UserId"].ToString()!),
                    Date = Convert.ToDateTime(r["Date"]),
                    EmployeeName = r["EmployeeName"].ToString()!,
                    DepartmentName = r["DepartmentName"] == DBNull.Value ? "" : (r["DepartmentName"].ToString() ?? ""),
                    ProfilePicture = pic,
                    Status = r["Status"] == DBNull.Value ? "Absent" : (r["Status"].ToString() ?? "Absent"),
                    CheckIn = r["CheckIn"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["CheckIn"]),
                    CheckOut = r["CheckOut"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["CheckOut"]),
                    BreakHours = r["BreakHours"] == DBNull.Value ? 0 : decimal.Parse(r["BreakHours"].ToString()!),
                    Late = r["Late"] == DBNull.Value ? 0 : int.Parse(r["Late"].ToString()!),
                    ProductionHours = r["ProductionHours"] == DBNull.Value ? 0 : decimal.Parse(r["ProductionHours"].ToString()!)
                });
            }
            return list;
        }

        public string UpdateAttendance(AdminAttendanceModel model)
        {
            string date = "'" + model.Date.ToString("yyyy-MM-dd") + "'";
            string checkIn = model.CheckIn.HasValue ? "'" + model.CheckIn.Value.ToString("yyyy-MM-dd HH:mm:ss") + "'" : "NULL";
            string checkOut = model.CheckOut.HasValue ? "'" + model.CheckOut.Value.ToString("yyyy-MM-dd HH:mm:ss") + "'" : "NULL";
            string status = string.IsNullOrWhiteSpace(model.Status) ? "NULL" : "N'" + model.Status.Replace("'", "''") + "'";
            string breakHours = model.BreakHours.ToString(CultureInfo.InvariantCulture);
            string prodHours = model.ProductionHours.ToString(CultureInfo.InvariantCulture);

            using var conn = OpenConn();
            string q = $"exec dbo.sp_EditAttendence {model.AttendanceId}, {date}, {checkIn}, {checkOut}, {model.Late}, {breakHours}, {prodHours}, {status}";
            using var cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
            return "Attendance Updated Successfully";
        }
    }
}