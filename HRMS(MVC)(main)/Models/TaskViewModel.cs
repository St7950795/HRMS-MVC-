namespace HRMS_MVC__main_.Models
{
    public class TaskViewModel
    {
        public List<TaskProject> Projects { get; set; } = new();

        public List<TaskListItem> Tasks { get; set; } = new();

        public string Priority { get; set; } = "All";

        public DateTime? DueDate { get; set; }

        public int? ProjectId { get; set; }

        public string Status { get; set; } = "All";
    }
}