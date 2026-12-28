namespace HRMS_MVC__main_.Models
{
    public class Ticket
    {
        public int TicketId { get; set; }
        public string TicketNo { get; set; }
        public string Subject { get; set; }
        public string Description { get; set; }
        public string Priority { get; set; }
        public string Status { get; set; }

        public int RaisedBy { get; set; }
        public int AssignedTo { get; set; }

        public string RaisedByName { get; set; }
        public string AssignedToName { get; set; }
        public string AssignedByName { get; set; }

        public string CreatedAt { get; set; }
        public string AssignedDate { get; set; }
        public string StartedDate { get; set; }
        public string ResolvedDate { get; set; }
        public string ClosedDate { get; set; }

        public string UpdatedText { get; set; }
        public int CommentCount { get; set; }
    }

    public class TicketReply
    {
        public int ReplyId { get; set; }
        public string ReplyMessage { get; set; }
        public string RepliedBy { get; set; }
        public string RepliedAt { get; set; }
    }

    public class TicketEmployee
    {
        public int UserId { get; set; }
        public string EmployeeName { get; set; }
    }

    public class TicketResolution
    {
        public string Solution { get; set; }
        public string ResolutionNotes { get; set; }
        public string ResolvedDate { get; set; }
        public string ResolvedByName { get; set; }
    }

    public class TicketAttachment
    {
        public int AttachmentId { get; set; }
        public string FileName { get; set; }
        public string FilePath { get; set; }
        public string UploadedDate { get; set; }
    }

    public class TicketHistory
    {
        public string OldStatus { get; set; }
        public string NewStatus { get; set; }
        public string ChangedDate { get; set; }
        public string ChangedByName { get; set; }
        public string Remarks { get; set; }
    }
}
