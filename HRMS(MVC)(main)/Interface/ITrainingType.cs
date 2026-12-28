using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface ITrainingType
    {
        string addTrainingType(TrainingType t);

        List<TrainingType> getTrainingType();

        void EditTrainingType(TrainingType tt);
        void DeleteTrainingType(TrainingType tt);
    }
}
