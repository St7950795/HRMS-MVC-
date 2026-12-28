namespace HRMS_MVC__main_.Models
{
    public class TaskBoardProject
    {
        public int ProjectId { get; set; }

        public string ProjectName { get; set; } = string.Empty;

        public int TotalTasks => Tasks.Count;

        public int PendingTasks => Tasks.Count(t =>
            t.Status.Equals("Pending", StringComparison.OrdinalIgnoreCase));

        public int CompletedTasks => Tasks.Count(t =>
            t.Status.Equals("Completed", StringComparison.OrdinalIgnoreCase));

        public List<TaskBoardItem> Tasks { get; set; } = new();
    }
}