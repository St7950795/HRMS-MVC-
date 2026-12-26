using System.ComponentModel.DataAnnotations;

namespace HRMS_MVC__main_.Models
{
    public class ProjectForm
    {
        public int? ProjectId { get; set; }

        [Required]
        [StringLength(255)]
        public string ProjectName { get; set; } = string.Empty;

        [Required]
        [StringLength(255)]
        public string ClientName { get; set; } = string.Empty;

        [Required]
        [StringLength(1000)]
        public string Description { get; set; } = string.Empty;

        [Required]
        [DataType(DataType.Date)]
        public DateTime? StartDate { get; set; }

        [Required]
        [DataType(DataType.Date)]
        public DateTime? EndDate { get; set; }

        [Required]
        [StringLength(50)]
        public string Priority { get; set; } = string.Empty;

        [Required]
        [Range(0, double.MaxValue)]
        public double? ProjectValue { get; set; }

        [Required]
        [StringLength(50)]
        public string PriceType { get; set; } = string.Empty;

        [Required]
        [StringLength(50)]
        public string Status { get; set; } = string.Empty;

        [Required]
        public string ManagerName { get; set; } = string.Empty;

        public IFormFile? Logo { get; set; }

        public IFormFile? File { get; set; }

        public string? LogoPath { get; set; }

        public string? FilePath { get; set; }

        public List<int> SelectedMembers { get; set; } = new();

        public List<ProjectTeamOption> TeamMembers { get; set; } = new();
    }
}