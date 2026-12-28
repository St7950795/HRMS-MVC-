namespace HRMS_MVC__main_.Models
{
    public class ProjectListItem
    {
        public int ProjectId { get; set; }

        public string ProjectName { get; set; } = string.Empty;

        public string Description { get; set; } = string.Empty;

        public string ManagerName { get; set; } = string.Empty;

        public DateTime EndDate { get; set; }
        public string Priority { get; set; } = string.Empty;
        public string Status { get; set; } = string.Empty;
        public int MemberCount { get; set; }
        public int CompletedTasks { get; set; }
        public int TotalTasks { get; set; }
        public List<ProjectMember> Members { get; set; }
            = new List<ProjectMember>();
    }
}
