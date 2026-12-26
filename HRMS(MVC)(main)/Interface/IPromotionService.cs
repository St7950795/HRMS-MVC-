using System.Data;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IPromotionService
    {
        List<Promotion> GetAllPromotions();
        Promotion GetPromotionById(int id);
        void AddPromotion(Promotion promotion);
        void UpdatePromotion(Promotion promotion);
        void DeletePromotion(int id);

        DataTable GetEmployees();
        DataTable GetDesignations();
        DataTable GetTodaysPromotions(int userId);
        void UpdateEmployeeDesignation(int userId, string designationTo);
        string GetEmployeeEmail(int userId);
        void SendPromotionEmail(string employeeEmail, string employeeName, string designation, DateTime promotionDate);
    }
}
