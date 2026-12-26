using System.Data;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface;

public interface IResignationService
{
    List<Resignation> GetAllResignations();
    Resignation GetResignationById(int id);
    void AddResignation(Resignation resignation);
    void UpdateResignation(Resignation resignation);
    void DeleteResignation(int id);

    DataTable GetEmployees();
    int GetDepartmentIdByUser(int userId);
    string GetEmployeeEmail(int userId);

    void SendResignationEmail(string employeeEmail, string employeeName,
        DateTime noticeDate, DateTime resignDate, string reason);
}