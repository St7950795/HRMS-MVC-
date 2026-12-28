namespace HRMS_MVC__main_.Models
{
    public class Promotion
    {
        public int PromotionId { get; set; }
        public int UserId { get; set; }
        public string EmployeeName { get; set; }
        public string ProfilePicture { get; set; }
        public string DesignationFrom { get; set; }
        public string DesignationTo { get; set; }
        public DateTime PromotionDate { get; set; }
    }
}
