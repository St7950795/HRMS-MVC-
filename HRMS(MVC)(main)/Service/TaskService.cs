using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;
using System.Data;

namespace HRMS_MVC__main_.Service
{
    public class TaskService : ITaskService
    {
        private readonly string _connectionString;

        public TaskService(IConfiguration configuration)
        {
            _connectionString = configuration
                .GetConnectionString("HRMSConnection")
                ?? throw new InvalidOperationException(
                    "HRMSConnection is missing.");
        }

        // Fetch individual tasks
        public List<TaskListItem> GetTasks()
        {
            var tasks = new List<TaskListItem>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.GetTasks", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                tasks.Add(new TaskListItem
                {
                    TaskId = (int)rdr["TaskId"],

                    ProjectId = (int)rdr["ProjectId"],

                    ProjectName = rdr["ProjectName"].ToString()
                        ?? string.Empty,

                    Title = rdr["Title"].ToString()
                        ?? string.Empty,

                    Priority = rdr["Priority"].ToString()
                        ?? string.Empty,

                    Status = rdr["Status"].ToString()
                        ?? string.Empty,

                    Deadline = rdr["Deadline"] as DateTime?,

                    Percentage = rdr["Percentage"] == DBNull.Value
                        ? 0 : Convert.ToDecimal(rdr["Percentage"]),

                    BoardDueDate = rdr["BoardDueDate"] as DateTime?
                });
            }

            return tasks;
        }

        // Fetch project cards with priority and date filters
        public List<TaskProject> GetTaskProjects(
            string priority = "All",
            DateTime? dueDate = null)
        {
            var projects = new List<TaskProject>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.AllTaks", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@Priority", SqlDbType.NVarChar, 50)
                .Value = string.IsNullOrWhiteSpace(priority)
                    ? "All" : priority;

            cmd.Parameters.Add("@DueDate", SqlDbType.Date).Value =
                (object?)dueDate ?? DBNull.Value;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                projects.Add(new TaskProject
                {
                    ProjectId = (int)rdr["ProjectId"],

                    ProjectName = rdr["ProjectName"].ToString()
                        ?? string.Empty,

                    LogoPath = rdr["LogoPath"] as string,

                    Deadline = rdr["Deadline"] as DateTime?,

                    ProjectValue = rdr["ProjectValue"] == DBNull.Value
                        ? 0 : Convert.ToDouble(rdr["ProjectValue"]),

                    TotalHours = rdr["TotalHours"] == DBNull.Value
                        ? 0 : Convert.ToDecimal(rdr["TotalHours"]),

                    TotalTasks = Convert.ToInt32(rdr["TotalTasks"]),

                    CompletedTasks = Convert.ToInt32(
                        rdr["CompletedTasks"]),

                    CompletionPercentage = Convert.ToDecimal(
                        rdr["CompletionPercentage"])
                });
            }

            return projects;
        }


        public int AddTask(TaskForm model)
        {
            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.AddTask", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@ProjectId", SqlDbType.Int)
                .Value = model.ProjectId
                ?? throw new ArgumentException("Project is required.");

            cmd.Parameters.Add("@Title", SqlDbType.NVarChar, 255)
                .Value = model.Title;

            cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 1000)
                .Value = model.Description ?? string.Empty;

            cmd.Parameters.Add("@Status", SqlDbType.NVarChar, 50)
                .Value = model.Status;

            cmd.Parameters.Add("@Priority", SqlDbType.NVarChar, 50)
                .Value = model.Priority;

            cmd.Parameters.Add("@Deadline", SqlDbType.DateTime2)
                .Value = (object?)model.Deadline ?? DBNull.Value;

            cmd.Parameters.Add("@FilePath", SqlDbType.NVarChar, 255)
                .Value = (object?)model.FilePath ?? DBNull.Value;

            conn.Open();

            return Convert.ToInt32(cmd.ExecuteScalar());
        }
    }
}