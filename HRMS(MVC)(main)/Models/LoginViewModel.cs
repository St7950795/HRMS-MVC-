using System.ComponentModel.DataAnnotations;

namespace HRMS_MVC__main_.Models;

public sealed class LoginViewModel
{
    [Required, EmailAddress, MaxLength(256)]
    public string EmailAddress { get; set; } = "";

    [Required, DataType(DataType.Password), MaxLength(1024)]
    public string Password { get; set; } = "";

    public bool RememberMe { get; set; }
}
