namespace HRMS_MVC__main_.Models
{
    public class Adminfileupload
    {
        public int Id { get; set; }
        public int UserId { get; set; }

        public int DocId { get; set; }

        public string FileName { get; set; }

        public string FilePath { get; set; }

        public IFormFile File { get; set; }

        public string? FirstName { get; set; }
        public string? LastName { get; set; }
    }
}
