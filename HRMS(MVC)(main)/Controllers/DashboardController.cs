using HRMS_MVC__main_.Models;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize, ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public class DashboardController(IDashboardService service) : Controller
{
    private Account Current => (Account)HttpContext.Items[typeof(Account)]!;

    [HttpGet("/Admin"), Authorize(Roles = "Admin")]
    public IActionResult Admin(int? year) => Show(year);

    [HttpGet("/Manager"), Authorize(Roles = "Manager")]
    public IActionResult Manager(int? year) => Show(year);

    [HttpGet("/Employee"), Authorize(Roles = "Employee")]
    public IActionResult Employee(int? year) => Show(year);

    private IActionResult Show(int? year) => View(service.Load(Current,
        year is >= 1900 and <= 9998 ? year.Value : DateTime.Today.Year));

    [HttpGet, Authorize(Roles = "Admin")]
    public IActionResult Excel(int year)
    {
        if (year is < 1900 or > 9998) return BadRequest();
        return File(new DashboardExportService().CreateExcel(service.Load(Current, year)),
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", $"Dashboard-{year}.xlsx");
    }

    [HttpGet]
    public IActionResult Csv(int year)
    {
        if (year is < 1900 or > 9998) return BadRequest();
        return File(new DashboardExportService().CreateCsv(service.Load(Current, year)),
            "text/csv; charset=utf-8", $"Dashboard-{year}.csv");
    }

    [HttpGet]
    public IActionResult Photo(int? id, bool project = false)
    {
        var path = project ? service.FindProject(Current, id ?? 0)?.Picture
            : service.FindProfile(Current, id ?? Current.Id)?.Picture;
        var name = Path.GetFileName(path);
        if (!string.IsNullOrEmpty(name) && name.All(c => char.IsLetterOrDigit(c) || c is '.' or '-' or '_')
            && Path.GetExtension(name).ToLowerInvariant() is ".jpg" or ".jpeg" or ".png" or ".webp")
        {
            var folder = project ? "projects" : "profiles";
            var url = $"/assets/img/{folder}/{name}";
            var env = HttpContext.RequestServices.GetRequiredService<IWebHostEnvironment>();
            if (env.WebRootFileProvider.GetFileInfo(url).Exists) return Redirect(url);
        }
        return Redirect("/assets/img/profiles/avatar-02.jpg");
    }

    private IActionResult Finish(string message)
    {
        TempData["Message"] = message;
        return RedirectToAction(Current.Role);
    }

    [HttpPost]
    public IActionResult Attendance(bool checkOut) =>
        Finish(service.RecordAttendance(Current, DateTime.Now, checkOut));

    [HttpPost]
    public IActionResult Leave(LeaveForm form) =>
        Finish(ModelState.IsValid && form.Start != default && form.End != default
            ? service.RequestLeave(Current, form) : "Check the leave dates.");

    [HttpPost, Authorize(Roles = "Admin,Manager")]
    public IActionResult Decide(int id, bool approve) =>
        Finish(service.DecideLeave(Current, id, approve));

    [HttpPost]
    public IActionResult Complete(int id) => Finish(service.CompleteTask(Current, id));

    [HttpPost, Authorize(Roles = "Admin")]
    public IActionResult Project(DashboardProjectForm form) =>
        Finish(ModelState.IsValid && form.Start != default && form.Deadline != default
            ? service.AddProject(Current, form) : "Check the project dates.");
}
