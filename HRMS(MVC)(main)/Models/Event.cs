namespace HRMS_MVC__main_.Models
{
    public class Event
    {
        public int Eventid { get; set; }

        public string Eventtitle { get; set; } 

        public string date { get; set; }

        public int Eventypeid { get; set; }

        public string status { get; set; } 

        // For displaying Event Type details
        public string EventTypeName { get; set; } 

        public string EventColor { get; set; } 
    }
}
