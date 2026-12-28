namespace HRMS_MVC__main_.Models;

public record Account(int Id, string Name, string Email, string Role, int? DepartmentId = null);
