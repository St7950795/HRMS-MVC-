using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IProjectService
    {
        List<ProjectListItem> GetProjects();
        List<ProjectTeamOption> GetTeamMembers(int? projectId = null);
        void SaveProject(ProjectForm model);
        ProjectForm? GetProjectForEdit(int projectId);
        int DeleteProject(int projectId);
    }
}
