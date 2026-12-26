using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;
using System.Data;

namespace HRMS_MVC__main_.Service
{
    public class TaskBoardService : ITaskBoardService
    {
        private readonly string _connectionString;

        public TaskBoardService(IConfiguration configuration)
        {
            _connectionString = configuration
                .GetConnectionString("HRMSConnection")
                ?? throw new InvalidOperationException(
                    "HRMSConnection not found.");
        }

        // Get all projects with tasks and member images
        public List<TaskBoardProject> GetTaskBoardProjects()
        {
            var projects = new Dictionary<int, TaskBoardProject>();

            var taskMap = new Dictionary<int, TaskBoardItem>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            conn.Open();

            // Get projects including those without tasks
            using (SqlCommand cmd =
                new SqlCommand("dbo.GetProjectList", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                using SqlDataReader rdr = cmd.ExecuteReader();

                while (rdr.Read())
                {
                    int projectId = Convert.ToInt32(rdr["ProjectId"]);

                    projects[projectId] = new TaskBoardProject
                    {
                        ProjectId = projectId,

                        ProjectName = rdr["ProjectName"].ToString()
                            ?? string.Empty
                    };
                }
            }

            // Get tasks with latest percentage and due date
            using (SqlCommand cmd =
                new SqlCommand("dbo.GetTasks", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                using SqlDataReader rdr = cmd.ExecuteReader();

                while (rdr.Read())
                {
                    int projectId = Convert.ToInt32(rdr["ProjectId"]);

                    if (!projects.TryGetValue(projectId, out var project))
                    {
                        project = new TaskBoardProject
                        {
                            ProjectId = projectId,

                            ProjectName = rdr["ProjectName"].ToString()
                                ?? string.Empty
                        };

                        projects.Add(projectId, project);
                    }

                    var task = new TaskBoardItem
                    {
                        TaskId = Convert.ToInt32(rdr["TaskId"]),

                        ProjectId = projectId,

                        Title = rdr["Title"].ToString()
                            ?? string.Empty,

                        Priority = rdr["Priority"].ToString()?.Trim()
                            ?? string.Empty,

                        Status = rdr["Status"].ToString()?.Trim()
                            ?? string.Empty,

                        Percentage = Convert.ToInt32(rdr["Percentage"]),

                        BoardDueDate = rdr["BoardDueDate"] == DBNull.Value
                            ? null
                            : Convert.ToDateTime(rdr["BoardDueDate"])
                    };

                    project.Tasks.Add(task);

                    taskMap[task.TaskId] = task;
                }
            }

            // Get task member profile pictures
            using (SqlCommand cmd =
                new SqlCommand("dbo.GetTaskBoardMembers", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                using SqlDataReader rdr = cmd.ExecuteReader();

                while (rdr.Read())
                {
                    int taskId = Convert.ToInt32(rdr["TaskId"]);

                    string profilePicture =
                        rdr["ProfilePicture"].ToString()
                        ?? string.Empty;

                    if (taskMap.TryGetValue(taskId, out var task)
                        && !string.IsNullOrWhiteSpace(profilePicture))
                    {
                        task.Members.Add(profilePicture);
                    }
                }
            }

            return projects.Values.ToList();
        }

        // Active projects dropdown
        public List<TaskBoardProject> GetActiveProjects()
        {
            var projects = new List<TaskBoardProject>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.GetActiveTaskBoardProjects", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                projects.Add(new TaskBoardProject
                {
                    ProjectId = Convert.ToInt32(rdr["ProjectId"]),

                    ProjectName = rdr["ProjectName"].ToString()
                        ?? string.Empty
                });
            }

            return projects;
        }

        // Dynamic task dropdown based on selected project
        public List<TaskBoardItem> GetTasksByProject(int projectId)
        {
            var tasks = new List<TaskBoardItem>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.GetTasks", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                if (Convert.ToInt32(rdr["ProjectId"]) != projectId)
                    continue;

                tasks.Add(new TaskBoardItem
                {
                    TaskId = Convert.ToInt32(rdr["TaskId"]),

                    ProjectId = projectId,

                    Title = rdr["Title"].ToString()
         ?? string.Empty,

                    Percentage = Convert.ToInt32(rdr["Percentage"]),

                    BoardDueDate = rdr["BoardDueDate"] == DBNull.Value
         ? null
         : Convert.ToDateTime(rdr["BoardDueDate"])
                });
            }

            return tasks;
        }

        // Save task progress
        public void SaveTaskBoardProgress(TaskBoardForm model)
        {
            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.SaveTaskBoardProgress", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@ProjectId", SqlDbType.Int)
                .Value = model.ProjectId!.Value;

            cmd.Parameters.Add("@TaskId", SqlDbType.Int)
                .Value = model.TaskId!.Value;

            cmd.Parameters.Add("@Percentage", SqlDbType.Int)
                .Value = model.Percentage!.Value;

            cmd.Parameters.Add("@DueDate", SqlDbType.Date)
                .Value = model.DueDate!.Value;

            conn.Open();

            cmd.ExecuteNonQuery();
        }
    }
}