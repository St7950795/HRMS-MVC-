namespace HRMS_MVC__main_.Models
{
    public class TaskProject
    {
        public int ProjectId { get; set; }

        public string ProjectName { get; set; } = string.Empty;

        public string? LogoPath { get; set; }

        public DateTime? Deadline { get; set; }

        public double ProjectValue { get; set; }

        public decimal TotalHours { get; set; }

        public int TotalTasks { get; set; }

        public int CompletedTasks { get; set; }

        public decimal CompletionPercentage { get; set; }
    }
}
