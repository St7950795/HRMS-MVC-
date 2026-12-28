using HRMS_MVC__main_.Controllers;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface ITrainer
    {
        string addtrainer(Trainer t);

        List<Role> GetRole();

        List<Trainer> GetTrainers();

        void EditTrainer(Trainer t);
        void DeleteTrainer(Trainer t);

     

        
    }
}
