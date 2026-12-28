namespace HRMS_MVC__main_.Models
{
    public class TaskBoardItem
    {
        public int TaskId { get; set; }

        public int ProjectId { get; set; }

        public string Title { get; set; } = string.Empty;

        public string Priority { get; set; } = string.Empty;

        public string Status { get; set; } = string.Empty;

        public int Percentage { get; set; }

        public DateTime? BoardDueDate { get; set; }

        public List<string> Members { get; set; } = new();
    }
}