using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize, ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public class DashboardController : Controller
{
    [HttpGet("/Admin"), Authorize(Roles = "Admin")]
    public IActionResult Admin() => View();

    [HttpGet("/Manager"), Authorize(Roles = "Manager")]
    public IActionResult Manager() => View();

    [HttpGet("/Employee"), Authorize(Roles = "Employee")]
    public IActionResult Employee() => View();
}
