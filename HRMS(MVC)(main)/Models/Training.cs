namespace HRMS_MVC__main_.Models
{
    public class Training
    {
        public int TrainingId { get; set; }
        public int TrainerId { get; set; }
        public int TrainingTypeId { get; set; }
        public int UserId { get; set; }
        public decimal TrainingCost { get; set; }
        public string Description { get; set; }
        public string Status { get; set; }
        public string StartDate { get; set; }
        public string EndDate { get; set; }


        public string TrainerName { get; set; }
        public string TrainingTypeName { get; set; }
        public string EmployeeName { get; set; }


    }
}
