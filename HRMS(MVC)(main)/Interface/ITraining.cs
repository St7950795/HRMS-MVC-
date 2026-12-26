using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface ITraining
    {
        void addTraining(Training tr);

        List<Trainer> GetTrainers();
        List<TrainingType> getTrainingType();
        List<User> GetUser();
        List<Training> GetTraining();


        void EditTraining(Training tr);
        void DeleteTraining(Training tr);
    }

}
