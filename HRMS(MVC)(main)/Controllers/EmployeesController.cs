using HRMS_MVC__main_.Models;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Admin"), ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public class EmployeesController(IDashboardService dashboard, EmployeeAdministrationService employees) : Controller
{
    private Account Current => (Account)HttpContext.Items[typeof(Account)]!;

    [HttpGet]
    public IActionResult AddDepartment() => View("Setup", new SetupPage("Department",
        dashboard.ListDepartments(Current).Select(d => new Entry(d.Name, d.Status))));

    [HttpGet]
    public IActionResult AddRole() => View("Setup", new SetupPage("Role",
        employees.Roles().Rows.Cast<System.Data.DataRow>().Select(r => new Entry($"{r[0]}", $"{r[1]}"))));

    [HttpGet]
    public IActionResult AddDesignation() => View("Setup", new SetupPage("Designation",
        employees.Designations().Rows.Cast<System.Data.DataRow>().Select(r => new Entry($"{r[0]}", $"{r[2]}", $"{r[1]}")),
        employees.Departments()));

    [HttpPost]
    public IActionResult Save(string kind, string? name, int departmentId)
    {
        if (kind is not ("Department" or "Designation" or "Role")) return BadRequest();
        name = name?.Trim();
        TempData["Message"] = string.IsNullOrEmpty(name) || name.Length > 150
            ? "Enter a name of up to 150 characters."
            : kind switch {
                "Department" => dashboard.AddDepartment(Current, name),
                "Role" => employees.AddRole(name, Current.Name) ? "Role added." : "Role already exists.",
                _ => employees.AddDesignation(departmentId, name, Current.Name)
                    ? "Designation added." : "Check the department and duplicate designations."
            };
        return RedirectToAction("Add" + kind);
    }

    [HttpGet]
    public IActionResult List(string? q) => DirectoryView(q, false);

    [HttpGet]
    public IActionResult Grid(string? q) => DirectoryView(q, true);

    private IActionResult DirectoryView(string? q, bool grid)
    {
        var rows = employees.Employee(null).Rows.Cast<System.Data.DataRow>();
        if (!string.IsNullOrWhiteSpace(q))
            rows = rows.Where(r => r.ItemArray.Any(v => v?.ToString()?.Contains(q.Trim(), StringComparison.OrdinalIgnoreCase) == true));
        return View("Directory", new DirectoryPage(grid, q, rows.ToList()));
    }

    [HttpGet]
    public IActionResult Details(int? id)
    {
        var row = id.HasValue ? employees.Employee(id).Rows.Cast<System.Data.DataRow>().FirstOrDefault() : null;
        if (id.HasValue && row == null) return NotFound();
        return View(new DetailsPage(employees.Employees(), row));
    }
}
