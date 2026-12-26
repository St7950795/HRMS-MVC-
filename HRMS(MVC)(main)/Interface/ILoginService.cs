using HRMS_MVC__main_.Models;
namespace HRMS_MVC__main_.Interface;

public interface ILoginService
{
    Task<Account?> FindAsync(string email);
    Task<Account?> SignInAsync(string email, string password);
}

