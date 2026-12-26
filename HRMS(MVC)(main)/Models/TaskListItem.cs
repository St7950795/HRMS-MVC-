namespace HRMS_MVC__main_.Models
{
    public class TaskListItem
    {
        public int TaskId { get; set; }

        public int ProjectId { get; set; }

        public string ProjectName { get; set; } = string.Empty;

        public string Title { get; set; } = string.Empty;

        public string Priority { get; set; } = string.Empty;

        public string Status { get; set; } = string.Empty;

        public DateTime? Deadline { get; set; }

        public decimal Percentage { get; set; }

        public DateTime? BoardDueDate { get; set; }
    }
}
