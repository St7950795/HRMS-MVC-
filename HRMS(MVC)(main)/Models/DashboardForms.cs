#nullable disable
using System;

namespace HRMS_MVC__main_.Models
{
    public class LeaveForm
    {
        public int TypeId { get; set; }
        public DateTime Start { get; set; }
        public DateTime End { get; set; }
        public string Reason { get; set; }
    }

    public class DashboardProjectForm
    {
        public string Name { get; set; }
        public string Client { get; set; }
        public string Description { get; set; }
        public DateTime Start { get; set; }
        public DateTime Deadline { get; set; }
    }
}
