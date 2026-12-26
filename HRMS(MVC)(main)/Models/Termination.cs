namespace HRMS_MVC__main_.Models;

public class Termination
{
    public int TerminationId { get; set; }
    public int UserId { get; set; }
    public string EmployeeName { get; set; }
    public string ProfilePicture { get; set; }
    public string TerminationType { get; set; }
    public DateTime NoticeDate { get; set; }
    public DateTime ResignDate { get; set; }
    public string Reason { get; set; }
}