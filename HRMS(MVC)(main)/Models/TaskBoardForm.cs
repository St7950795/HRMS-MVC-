using System.ComponentModel.DataAnnotations;

namespace HRMS_MVC__main_.Models
{
    public class TaskBoardForm
    {
        [Required(ErrorMessage = "Please select a project.")]
        [Range(1, int.MaxValue)]
        public int? ProjectId { get; set; }

        [Required(ErrorMessage = "Please select a task.")]
        [Range(1, int.MaxValue)]
        public int? TaskId { get; set; }

        [Required(ErrorMessage = "Percentage is required.")]
        [Range(0, 100, ErrorMessage = "Percentage must be between 0 and 100.")]
        public int? Percentage { get; set; }

        [Required(ErrorMessage = "Due date is required.")]
        [DataType(DataType.Date)]
        public DateTime? DueDate { get; set; }
    }
}