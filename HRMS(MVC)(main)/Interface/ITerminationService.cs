using System.Data;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface;

public interface ITerminationService
{
    List<Termination> GetAllTerminations();
    Termination GetTerminationById(int id);
    void AddTermination(Termination termination);
    void UpdateTermination(Termination termination);
    void DeleteTermination(int id);

    DataTable GetEmployees();
    string GetEmployeeEmail(int userId);

    void SendTerminationEmail(string employeeEmail, string employeeName,
        string terminationType, DateTime noticeDate, DateTime resignDate, string reason);
}