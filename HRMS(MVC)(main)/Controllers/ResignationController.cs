using System.Data;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Admin")]
[Route("Resignation")]
public class ResignationController : Controller
{
    private readonly IResignationService service;

    public ResignationController(IResignationService service)
    {
        this.service = service;
    }

    [HttpGet("")]
    public IActionResult Index()
    {
        ViewBag.Employees = service.GetEmployees();
        return View(service.GetAllResignations());
    }

    [HttpGet("Edit/{id:int}")]
    public IActionResult Edit(int id)
    {
        Resignation r = service.GetResignationById(id);
        if (r.ResignationId == 0)
        {
            return Redirect("/Resignation");
        }

        ViewBag.EditResignation = r;
        ViewBag.Employees = service.GetEmployees();
        return View("Index", service.GetAllResignations());
    }


    [HttpGet("Add")]
    public IActionResult Add()
    {
        ViewBag.Employees = service.GetEmployees();
        return View();
    }

  
    [HttpPost("Add")]
    public IActionResult Create(int userId, DateTime noticeDate, DateTime resignDate, string? reason)
    {
        if (reason == null) { reason = ""; }
        reason = reason.Trim();

        string problem = CheckInput(userId, noticeDate, resignDate, reason);
        if (problem != "")
        {
            TempData["Error"] = problem;
            return Redirect("/Resignation/Add");
        }

        int departmentId = service.GetDepartmentIdByUser(userId);
        if (departmentId == 0)
        {
            TempData["Error"] = "Selected employee has no department.";
            return Redirect("/Resignation/Add");
        }

        Resignation r = new Resignation();
        r.UserId = userId;
        r.DepartmentId = departmentId;
        r.NoticeDate = noticeDate;
        r.ResignDate = resignDate;
        r.Reason = reason;

        service.AddResignation(r);

        string employeeEmail = service.GetEmployeeEmail(userId);
        string emailProblem = "";
        if (employeeEmail != "")
        {
            emailProblem = SendEmail(employeeEmail, GetEmployeeName(userId), noticeDate, resignDate, reason);
        }

        TempData["Message"] = "Resignation Added Successfully!!!";
        if (emailProblem != "")
        {
            TempData["Error"] = "The resignation is saved, but the email could not be sent: " + emailProblem;
        }

        return Redirect("/Resignation");
    }

    [HttpPost("Update")]
    public IActionResult Update(int resignationId, int userId, DateTime noticeDate, DateTime resignDate, string? reason)
    {
        if (reason == null) { reason = ""; }
        reason = reason.Trim();

        if (resignationId == 0)
        {
            return Redirect("/Resignation");
        }

        string problem = CheckInput(userId, noticeDate, resignDate, reason);
        if (problem != "")
        {
            TempData["Error"] = problem;
            return Redirect("/Resignation");
        }

        int departmentId = service.GetDepartmentIdByUser(userId);
        if (departmentId == 0)
        {
            TempData["Error"] = "Selected employee has no department.";
            return Redirect("/Resignation");
        }

        Resignation r = new Resignation();
        r.ResignationId = resignationId;
        r.UserId = userId;
        r.DepartmentId = departmentId;
        r.NoticeDate = noticeDate;
        r.ResignDate = resignDate;
        r.Reason = reason;

        service.UpdateResignation(r);

        TempData["Message"] = "Resignation Updated Successfully!!!";
        return Redirect("/Resignation");
    }

 
    [HttpPost("Delete/{id:int}")]
    public IActionResult Delete(int id)
    {
        service.DeleteResignation(id);
        TempData["Message"] = "Resignation Deleted Successfully!!!";
        return Redirect("/Resignation");
    }

    private string CheckInput(int userId, DateTime noticeDate, DateTime resignDate, string reason)
    {
        if (userId == 0 || noticeDate == DateTime.MinValue || resignDate == DateTime.MinValue || reason == "")
        {
            return "Select the employee, both dates and enter a reason.";
        }
        if (resignDate < noticeDate)
        {
            return "The resignation date cannot be before the notice date.";
        }
        if (reason.Length > 500)
        {
            return "The reason can be up to 500 characters.";
        }
        return "";
    }

 
    private string GetEmployeeName(int userId)
    {
        DataTable dt = service.GetEmployees();
        foreach (DataRow row in dt.Rows)
        {
            if (int.Parse(row["UserId"].ToString()!) == userId)
            {
                return row["FullName"].ToString()!;
            }
        }
        return "";
    }

  
    private string SendEmail(string employeeEmail, string employeeName, DateTime noticeDate, DateTime resignDate, string reason)
    {
        try
        {
            service.SendResignationEmail(employeeEmail, employeeName, noticeDate, resignDate, reason);
            return "";
        }
        catch (Exception ex)
        {
            return ex.Message;
        }
    }
}