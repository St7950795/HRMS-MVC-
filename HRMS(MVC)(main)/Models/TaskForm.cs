using System.ComponentModel.DataAnnotations;

namespace HRMS_MVC__main_.Models
{
    public class TaskForm
    {
        [Required]
        public int? ProjectId { get; set; }

        [Required]
        [StringLength(255)]
        public string Title { get; set; } = string.Empty;

        [StringLength(1000)]
        public string? Description { get; set; }

        [Required]
        public string Status { get; set; } = "Pending";

        [Required]
        public string Priority { get; set; } = string.Empty;

        [Required]
        [DataType(DataType.Date)]
        public DateTime? Deadline { get; set; }

        public IFormFile? File { get; set; }

        public string? FilePath { get; set; }

        public List<TaskProject> Projects { get; set; } = new();
    }
}
