using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface ITaskService
    {
        List<TaskListItem> GetTasks();

        List<TaskProject> GetTaskProjects(
            string priority = "All",
            DateTime? dueDate = null);

        int AddTask(TaskForm model);
    }
}
