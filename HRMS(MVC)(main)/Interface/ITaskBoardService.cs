using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface ITaskBoardService
    {
        List<TaskBoardProject> GetTaskBoardProjects();

        List<TaskBoardProject> GetActiveProjects();

        List<TaskBoardItem> GetTasksByProject(int projectId);

        void SaveTaskBoardProgress(TaskBoardForm model);
    }
}