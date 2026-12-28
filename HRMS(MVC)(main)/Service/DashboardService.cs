#nullable disable
using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
namespace HRMS_MVC__main_.Service
{
    public class DashboardService(HrmsDatabase database) : IDashboardService
    {
        public IList<DepartmentRow> ListDepartments(Account account)
        {
            var departments = new List<DepartmentRow>();
            if (account.Role != "Admin") return departments;

            using (var connection = database.Open())
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_ListDepartments", connection))
            using (var row = command.ExecuteReader())
                while (row.Read())
                    departments.Add(new DepartmentRow { Name = row.GetString(0), Status = row.GetString(1) });
            return departments;
        }

        public string AddDepartment(Account account, string name)
        {
            if (account.Role != "Admin") return "Only admins can add departments.";
            if (string.IsNullOrWhiteSpace(name) || name.Trim().Length > 150)
                return "Enter a department name of up to 150 characters.";

            using (var connection = database.Open())
            using (var transaction = connection.BeginTransaction(IsolationLevel.Serializable))
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_AddDepartment", connection, transaction))
            {
                command.Parameters.Add("@name", SqlDbType.NVarChar, 150).Value = name.Trim();
                command.Parameters.Add("@createdBy", SqlDbType.NVarChar, 256).Value = account.Name;
                bool saved = (int)command.ExecuteScalar() == 1;
                transaction.Commit();
                return saved ? "Department added." : "A department with that name already exists.";
            }
        }

        public Dashboard Load(Account account, int year)
        {
            using (var connection = database.Open())
            {
                var dashboard = new Dashboard { Account = account, Year = year };
                dashboard.People = Read(connection, "dbo.Hrms_ListPeople",
                    account, year, ReadProfile);
                dashboard.Profile = dashboard.People.First(person => person.Id == account.Id);
                dashboard.Attendance = Read(connection, "dbo.Hrms_ListAttendance",
                    account, year, row => new AttendanceRow
                    {
                        Name = Text(row, 0), Date = row.GetDateTime(1), CheckIn = Date(row, 2),
                        CheckOut = Date(row, 3), Hours = row.GetDecimal(4), Status = Text(row, 5)
                    });
                dashboard.Leaves = Read(connection, "dbo.Hrms_ListLeave",
                    account, year, row => new LeaveRow
                    {
                        Id = row.GetInt32(0), UserId = row.GetInt32(1), Name = Text(row, 2), Type = Text(row, 3),
                        Start = row.GetDateTime(4), End = row.GetDateTime(5), Days = row.GetInt32(6), Status = Text(row, 7)
                    });
                dashboard.LeaveTypes = Read(connection, "dbo.Hrms_ListLeaveTypes", account, year,
                    row => new LeaveType { Id = row.GetInt32(0), Name = Text(row, 1) });
                var balance = Read(connection, "dbo.Hrms_LeaveBalance", account, year,
                    row => new { Total = row.GetInt32(0), Used = row.GetInt32(1) }).Single();
                dashboard.TotalLeave = balance.Total;
                dashboard.UsedLeave = balance.Used;
                dashboard.Projects = Read(connection, "dbo.Hrms_ListProjects", account, year, ReadProject);
                dashboard.Tasks = Read(connection, "dbo.Hrms_ListTasks",
                    account, year, row => new TaskRow
                    {
                        Id = row.GetInt32(0), Name = Text(row, 1), Project = Text(row, 2),
                        Deadline = row.GetDateTime(3), Status = Text(row, 4)
                    });
                if (account.Role == "Admin")
                {
                    dashboard.AdminSummary = Read(connection, "dbo.Hrms_AdminDashboardSummary", account, year,
                        row => new AdminDashboardSummary
                        {
                            AttendanceRecords = row.GetInt32(0), Present = row.GetInt32(1), Absent = row.GetInt32(2),
                            ProductionHours = row.GetDecimal(3), OvertimeHours = row.GetDecimal(4),
                            BreakHours = row.GetDecimal(5), WorkingHours = row.GetDecimal(6),
                            Projects = row.GetInt32(7), Clients = row.GetInt32(8), Tasks = row.GetInt32(9),
                            Completed = row.GetInt32(10), OnHold = row.GetInt32(11),
                            InProgress = row.GetInt32(12), Pending = row.GetInt32(13), NewHires = row.GetInt32(14)
                        }).Single();
                    dashboard.AdminSummary.Items = Read(connection, "dbo.Hrms_AdminDashboardItems", account, year,
                        row => new AdminDashboardItem { Category = Text(row, 0), Title = Text(row, 1), Date = row.GetDateTime(2) });
                }
                return dashboard;
            }
        }

        public Profile FindProfile(Account account, int profileId)
        {
            using (var connection = database.Open())
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_FindProfile", connection))
            {
                AddAccount(command, account);
                command.Parameters.Add("@profile", SqlDbType.Int).Value = profileId;
                using (var row = command.ExecuteReader()) return row.Read() ? ReadProfile(row) : null;
            }
        }

        public ProjectRow FindProject(Account account, int projectId)
        {
            using (var connection = database.Open())
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_FindProject", connection))
            {
                AddAccount(command, account);
                command.Parameters.Add("@project", SqlDbType.Int).Value = projectId;
                using (var row = command.ExecuteReader()) return row.Read() ? ReadProject(row) : null;
            }
        }

        public string AddProject(Account account, DashboardProjectForm form)
        {
            if (account.Role != "Admin") return "Only admins can add projects.";
            if (string.IsNullOrWhiteSpace(form.Name) || form.Name.Length > 150 ||
                string.IsNullOrWhiteSpace(form.Client) || form.Client.Length > 150 ||
                form.Description == null || form.Description.Length > 1000 || form.Start > form.Deadline)
                return "Enter a project name, client, and valid dates.";

            using (var connection = database.Open())
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_AddProject", connection))
            {
                command.Parameters.Add("@name", SqlDbType.NVarChar, 150).Value = form.Name.Trim();
                command.Parameters.Add("@client", SqlDbType.NVarChar, 150).Value = form.Client.Trim();
                command.Parameters.Add("@description", SqlDbType.NVarChar, 1000).Value = form.Description.Trim();
                command.Parameters.Add("@start", SqlDbType.Date).Value = form.Start.Date;
                command.Parameters.Add("@deadline", SqlDbType.Date).Value = form.Deadline.Date;
                command.ExecuteNonQuery();
                return "Project added.";
            }
        }

        public string RequestLeave(Account account, LeaveForm form)
        {
            if (form.Start > form.End || (form.End - form.Start).TotalDays > 365 ||
                string.IsNullOrWhiteSpace(form.Reason) || form.Reason.Length > 1000)
                return "Enter a valid date range and a reason of up to 1,000 characters.";

            using (var connection = database.Open())
            using (var transaction = connection.BeginTransaction(IsolationLevel.Serializable))
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_RequestLeave", connection, transaction))
            {
                command.Parameters.Add("@id", SqlDbType.Int).Value = account.Id;
                command.Parameters.Add("@type", SqlDbType.Int).Value = form.TypeId;
                command.Parameters.Add("@from", SqlDbType.Date).Value = form.Start.Date;
                command.Parameters.Add("@to", SqlDbType.Date).Value = form.End.Date;
                command.Parameters.Add("@reason", SqlDbType.NVarChar, 1000).Value = form.Reason.Trim();
                bool saved = (int)command.ExecuteScalar() == 1;
                transaction.Commit();
                return saved ? "Leave request submitted." : "Check your leave balance and existing requests for those dates.";
            }
        }

        public string DecideLeave(Account account, int leaveId, bool approve)
        {
            using (var connection = database.Open())
            using (var transaction = connection.BeginTransaction(IsolationLevel.Serializable))
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_DecideLeave", connection, transaction))
            {
                AddAccount(command, account);
                command.Parameters.Add("@leave", SqlDbType.Int).Value = leaveId;
                command.Parameters.Add("@approve", SqlDbType.Bit).Value = approve;
                command.Parameters.Add("@status", SqlDbType.NVarChar, 10).Value = approve ? "Approved" : "Rejected";
                command.Parameters.Add("@reviewer", SqlDbType.NVarChar, 256).Value = account.Name;
                bool saved = (int)command.ExecuteScalar() == 1;
                transaction.Commit();
                return saved ? "Leave decision saved." : "The request could not be updated. Check its status, access, and leave balance.";
            }
        }

        public string RecordAttendance(Account account, DateTime now, bool checkOut)
        {
            using (var connection = database.Open())
            using (var transaction = connection.BeginTransaction(IsolationLevel.Serializable))
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_RecordAttendance", connection, transaction))
            {
                command.Parameters.Add("@id", SqlDbType.Int).Value = account.Id;
                command.Parameters.Add("@today", SqlDbType.Date).Value = now.Date;
                command.Parameters.Add("@now", SqlDbType.DateTime2).Value = now;
                command.Parameters.Add("@out", SqlDbType.Bit).Value = checkOut;
                bool saved = (int)command.ExecuteScalar() == 1;
                transaction.Commit();
                return saved ? (checkOut ? "Checked out." : "Checked in.") : "Today's attendance could not be updated.";
            }
        }

        public string CompleteTask(Account account, int taskId)
        {
            using (var connection = database.Open())
            using (var command = HrmsDatabase.Procedure("dbo.Hrms_CompleteTask", connection))
            {
                AddAccount(command, account);
                command.Parameters.Add("@task", SqlDbType.Int).Value = taskId;
                return (int)command.ExecuteScalar() == 1 ? "Task completed." : "The task could not be updated.";
            }
        }

        private static List<T> Read<T>(SqlConnection connection, string procedure, Account account, int year, Func<SqlDataReader, T> map)
        {
            var items = new List<T>();
            using (var command = HrmsDatabase.Procedure(procedure, connection))
            {
                AddAccount(command, account);
                command.Parameters.Add("@start", SqlDbType.Date).Value = new DateTime(year, 1, 1);
                command.Parameters.Add("@end", SqlDbType.Date).Value = new DateTime(year + 1, 1, 1);
                using (var row = command.ExecuteReader())
                    while (row.Read()) items.Add(map(row));
            }
            return items;
        }

        private static void AddAccount(SqlCommand command, Account account)
        {
            command.Parameters.Add("@id", SqlDbType.Int).Value = account.Id;
            command.Parameters.Add("@role", SqlDbType.NVarChar, 20).Value = account.Role;
            command.Parameters.Add("@department", SqlDbType.Int).Value = (object)account.DepartmentId ?? DBNull.Value;
        }

        private static Profile ReadProfile(SqlDataReader row)
        {
            return new Profile
            {
                Id = row.GetInt32(0), Name = Text(row, 1), Email = Text(row, 2), Phone = Text(row, 3),
                Department = Text(row, 4), Designation = Text(row, 5), Joined = row.GetDateTime(6), Picture = Text(row, 7)
            };
        }

        private static ProjectRow ReadProject(SqlDataReader row)
        {
            return new ProjectRow
            {
                Id = row.GetInt32(0), Name = Text(row, 1), Manager = Text(row, 2), Deadline = row.GetDateTime(3),
                Status = Text(row, 4), Picture = Text(row, 5)
            };
        }

        private static string Text(SqlDataReader row, int column) => row.IsDBNull(column) ? "" : row.GetString(column);
        private static DateTime? Date(SqlDataReader row, int column) => row.IsDBNull(column) ? (DateTime?)null : row.GetDateTime(column);
    }
}
