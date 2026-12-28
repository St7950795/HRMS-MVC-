using System.Data;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Admin")]
[Route("Termination")]
public class TerminationController : Controller
{
    private readonly ITerminationService service;

    private static readonly string[] Types =
    {
        "Lack of Skills", "Retirement", "Insubordination", "Misconduct",
        "Poor Performance", "Redundancy", "Absenteeism"
    };

    public TerminationController(ITerminationService service)
    {
        this.service = service;
    }

    
    [HttpGet("")]
    public IActionResult Index()
    {
        FillLists();
        return View(service.GetAllTerminations());
    }

  
    [HttpGet("Edit/{id:int}")]
    public IActionResult Edit(int id)
    {
        Termination t = service.GetTerminationById(id);
        if (t.TerminationId == 0)
        {
            return Redirect("/Termination");
        }

        ViewBag.EditTermination = t;
        FillLists();
        return View("Index", service.GetAllTerminations());
    }

   
    [HttpPost("Save")]
    public IActionResult Save(int terminationId, int userId, string? terminationType,
        DateTime noticeDate, DateTime resignDate, string? reason)
    {
        if (terminationType == null) { terminationType = ""; }
        if (reason == null) { reason = ""; }
        terminationType = terminationType.Trim();
        reason = reason.Trim();

        string problem = CheckInput(userId, terminationType, noticeDate, resignDate, reason);
        if (problem != "")
        {
            TempData["Error"] = problem;
            return Redirect("/Termination");
        }

        Termination t = new Termination();
        t.UserId = userId;
        t.TerminationType = terminationType;
        t.NoticeDate = noticeDate;
        t.ResignDate = resignDate;
        t.Reason = reason;

        if (terminationId == 0)
        {
            service.AddTermination(t);

            string employeeEmail = service.GetEmployeeEmail(userId);
            string emailProblem = "";
            if (employeeEmail != "")
            {
                emailProblem = SendEmail(employeeEmail, GetEmployeeName(userId), terminationType, noticeDate, resignDate, reason);
            }

            TempData["Message"] = "Termination Added Successfully!!!";
            if (emailProblem != "")
            {
                TempData["Error"] = "The termination is saved, but the email could not be sent: " + emailProblem;
            }
        }
        else
        {
            
            if (service.GetTerminationById(terminationId).TerminationId == 0)
            {
                return Redirect("/Termination");
            }

            t.TerminationId = terminationId;
            service.UpdateTermination(t);

            TempData["Message"] = "Termination Updated Successfully!!!";
        }

        return Redirect("/Termination");
    }

    [HttpPost("Delete/{id:int}")]
    public IActionResult Delete(int id)
    {
        service.DeleteTermination(id);
        TempData["Message"] = "Termination Deleted Successfully!!!";
        return Redirect("/Termination");
    }

    private void FillLists()
    {
        ViewBag.Employees = service.GetEmployees();
        ViewBag.Types = Types;
    }

    private string CheckInput(int userId, string terminationType, DateTime noticeDate, DateTime resignDate, string reason)
    {
        if (userId == 0 || terminationType == "" || noticeDate == DateTime.MinValue
            || resignDate == DateTime.MinValue || reason == "")
        {
            return "Select the employee, the termination type, both dates and enter a reason.";
        }
        if (Array.IndexOf(Types, terminationType) < 0)
        {
            return "Select a valid termination type.";
        }
        if (resignDate < noticeDate)
        {
            return "The termination date cannot be before the notice date.";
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
            if (int.Parse(row[0].ToString()!) == userId)
            {
                return row[1].ToString()!;
            }
        }
        return "";
    }

   
    private string SendEmail(string employeeEmail, string employeeName, string terminationType,
        DateTime noticeDate, DateTime resignDate, string reason)
    {
        try
        {
            service.SendTerminationEmail(employeeEmail, employeeName, terminationType, noticeDate, resignDate, reason);
            return "";
        }
        catch (Exception ex)
        {
            return ex.Message;
        }
    }
}