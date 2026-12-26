using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;
using System.Data;
using System.Xml.Linq;

namespace HRMS_MVC__main_.Service
{
    public class ProjectService : IProjectService
    {
        private readonly string _connectionString;

        public ProjectService(IConfiguration configuration)
        {
            _connectionString = configuration
                .GetConnectionString("HRMSConnection")
                ?? throw new InvalidOperationException(
                    "HRMSConnection is missing.");
        }

        // Project List and Project Grid
        public List<ProjectListItem> GetProjects()
        {
            var projects = new List<ProjectListItem>();

            var projectMap = new Dictionary<int, ProjectListItem>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.GetProjectList", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            // First result set - Project details
            while (rdr.Read())
            {
                var project = new ProjectListItem
                {
                    ProjectId = (int)rdr["ProjectId"],

                    ProjectName = rdr["ProjectName"].ToString()
                        ?? string.Empty,

                    Description = rdr["Description"].ToString()
                        ?? string.Empty,

                    ManagerName = rdr["ManagerName"].ToString()
                        ?? string.Empty,

                    EndDate = (DateTime)rdr["EndDate"],

                    Priority = rdr["Priority"].ToString()
                        ?? string.Empty,

                    Status = rdr["Status"].ToString()
                        ?? string.Empty,

                    MemberCount = (int)rdr["MemberCount"],

                    CompletedTasks = (int)rdr["CompletedTasks"],

                    TotalTasks = (int)rdr["TotalTasks"]
                };

                projects.Add(project);

                projectMap.Add(project.ProjectId, project);
            }

            // Second result set - Project team members
            if (rdr.NextResult())
            {
                while (rdr.Read())
                {
                    int projectId = (int)rdr["ProjectId"];

                    if (projectMap.TryGetValue(projectId, out var project))
                    {
                        project.Members.Add(new ProjectMember
                        {
                            ProjectId = projectId,

                            EmployeeName = rdr["EmployeeName"].ToString()
                                ?? string.Empty,

                            ProfilePicture = rdr["ProfilePicture"].ToString()
                                ?? string.Empty
                        });
                    }
                }
            }

            return projects;
        }

        // Fetch team members for Add and Edit Project
        public List<ProjectTeamOption> GetTeamMembers(int? projectId = null)
        {
            var members = new List<ProjectTeamOption>();

            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.GetProjectTeamOptions", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value =
                (object?)projectId ?? DBNull.Value;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                members.Add(new ProjectTeamOption
                {
                    UserId = (int)rdr["UserId"],

                    EmployeeName = rdr["EmployeeName"].ToString()
                        ?? string.Empty,

                    IsSelected = (bool)rdr["IsSelected"]
                });
            }

            return members;
        }

        // Add and Update Project
        public void SaveProject(ProjectForm model)
        {
            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.AddProject", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value =
                (object?)model.ProjectId ?? DBNull.Value;

            cmd.Parameters.Add("@ProjectName", SqlDbType.NVarChar, 255)
                .Value = model.ProjectName;

            cmd.Parameters.Add("@ClientName", SqlDbType.NVarChar, 255)
                .Value = model.ClientName;

            cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 1000)
                .Value = model.Description;

            cmd.Parameters.Add("@StartDate", SqlDbType.DateTime2).Value =
                (object?)model.StartDate ?? DBNull.Value;

            cmd.Parameters.Add("@EndDate", SqlDbType.DateTime2).Value =
                (object?)model.EndDate ?? DBNull.Value;

            cmd.Parameters.Add("@Priority", SqlDbType.NVarChar, 50)
                .Value = model.Priority;

            cmd.Parameters.Add("@ProjectValue", SqlDbType.Float).Value =
                (object?)model.ProjectValue ?? DBNull.Value;

            cmd.Parameters.Add("@PriceType", SqlDbType.NVarChar, 50)
                .Value = model.PriceType;

            cmd.Parameters.Add("@Status", SqlDbType.NVarChar, 50)
                .Value = model.Status;

            cmd.Parameters.Add("@ManagerName", SqlDbType.NVarChar, -1)
                .Value = model.ManagerName;

            cmd.Parameters.Add("@LogoPath", SqlDbType.NVarChar, 255).Value =
                (object?)model.LogoPath ?? DBNull.Value;

            cmd.Parameters.Add("@FilePath", SqlDbType.NVarChar, 255).Value =
                (object?)model.FilePath ?? DBNull.Value;

            // Convert selected employee IDs into XML
            XElement membersXml = new XElement("Members");

            foreach (int id in model.SelectedMembers)
            {
                membersXml.Add(new XElement("Id", id));
            }

            cmd.Parameters.Add("@TeamMembers", SqlDbType.Xml).Value =
                membersXml.ToString();

            conn.Open();

            cmd.ExecuteNonQuery();
        }

        // Fetch existing project details for editing
        public ProjectForm? GetProjectForEdit(int projectId)
        {
            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.GetProjectForEdit", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value =
                projectId;

            conn.Open();

            using SqlDataReader rdr = cmd.ExecuteReader();

            if (!rdr.Read())
            {
                return null;
            }

            var project = new ProjectForm
            {
                ProjectId = projectId,

                ProjectName = rdr["ProjectName"].ToString()
                    ?? string.Empty,

                ClientName = rdr["ClientName"].ToString()
                    ?? string.Empty,

                Description = rdr["Description"].ToString()
                    ?? string.Empty,

                StartDate = rdr["StartDate"] as DateTime?,

                EndDate = rdr["EndDate"] as DateTime?,

                Priority = rdr["Priority"].ToString()
                    ?? string.Empty,

                ProjectValue = rdr["ProjectValue"] == DBNull.Value
                    ? null : Convert.ToDouble(rdr["ProjectValue"]),

                PriceType = rdr["PriceType"].ToString()
                    ?? string.Empty,

                Status = rdr["Status"].ToString()
                    ?? string.Empty,

                ManagerName = rdr["ManagerName"].ToString()
                    ?? string.Empty
            };

            return project;
        }

        public int DeleteProject(int projectId)
        {
            using SqlConnection conn =
                new SqlConnection(_connectionString);

            using SqlCommand cmd =
                new SqlCommand("dbo.DeleteProject", conn);

            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value =
                projectId;

            conn.Open();

            return Convert.ToInt32(cmd.ExecuteScalar());
        }
    }
}