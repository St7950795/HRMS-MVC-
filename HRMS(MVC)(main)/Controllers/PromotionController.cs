using System.Data;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Admin")]
[Route("Promotion")]
public class PromotionController : Controller
{
    private readonly IPromotionService service;

    public PromotionController(IPromotionService service)
    {
        this.service = service;
    }

    private void LoadLists()
    {
        ViewBag.Employees = service.GetEmployees();
        ViewBag.Designations = service.GetDesignations();
    }

    
    [HttpGet("")]
    public IActionResult Index()
    {
        LoadLists();
        return View(service.GetAllPromotions());
    }

    
    [HttpGet("Edit/{id:int}")]
    public IActionResult Edit(int id)
    {
        Promotion p = service.GetPromotionById(id);
        if (p.PromotionId == 0)
        {
            return Redirect("/Promotion");
        }

        ViewBag.EditPromotion = p;
        LoadLists();
        return View("Index", service.GetAllPromotions());
    }

    
    [HttpPost("Save")]
    public IActionResult Save(int promotionId, int userId, string? designationFrom, string? designationTo, DateTime promotionDate)
    {
        if (designationFrom == null) { designationFrom = ""; }
        if (designationTo == null) { designationTo = ""; }

        if (userId == 0 || designationFrom == "" || designationTo == "" || promotionDate == DateTime.MinValue)
        {
            TempData["Error"] = "Select the employee, both designations and the promotion date.";
            return Redirect("/Promotion");
        }

        Promotion p = new Promotion();
        p.UserId = userId;
        p.DesignationFrom = designationFrom;
        p.DesignationTo = designationTo;
        p.PromotionDate = promotionDate;

        string emailProblem = "";

        if (promotionId == 0)
        {
            service.AddPromotion(p);

            if (p.PromotionDate.Date == DateTime.Today)
            {
                DataTable dt = service.GetTodaysPromotions(p.UserId);

                foreach (DataRow row in dt.Rows)
                {
                    int rowUserId = int.Parse(row["UserID"].ToString()!);
                    string employeeName = row["EmployeeName"].ToString()!;
                    string employeeEmail = service.GetEmployeeEmail(p.UserId);
                    string newDesignation = row["DesignationTo"].ToString()!;
                    DateTime date = DateTime.Parse(row["Date"].ToString()!);

                    service.UpdateEmployeeDesignation(rowUserId, newDesignation);

                    emailProblem = SendEmail(employeeEmail, employeeName, newDesignation, date);
                }
            }

            TempData["Message"] = "Promotion Added Successfully!!!";
        }
        else
        {
            p.PromotionId = promotionId;

            Promotion oldPromotion = service.GetPromotionById(p.PromotionId);

            service.UpdatePromotion(p);

            service.UpdateEmployeeDesignation(p.UserId, p.DesignationTo);

            if (oldPromotion.DesignationTo != p.DesignationTo ||
                oldPromotion.PromotionDate.Date != p.PromotionDate.Date)
            {
                DataTable dt = service.GetEmployees();

                string employeeName = "";
                string employeeEmail = service.GetEmployeeEmail(p.UserId);

                foreach (DataRow row in dt.Rows)
                {
                    if (int.Parse(row["UserId"].ToString()!) == p.UserId)
                    {
                        employeeName = row["FullName"].ToString()!;
                        break;
                    }
                }

                emailProblem = SendEmail(employeeEmail, employeeName, p.DesignationTo, p.PromotionDate);
            }

            TempData["Message"] = "Promotion Updated Successfully!!!";
        }

        if (emailProblem != "")
        {
            TempData["Error"] = "The promotion is saved, but the email could not be sent: " + emailProblem;
        }

        return Redirect("/Promotion");
    }

    [HttpPost("Delete/{id:int}")]
    public IActionResult Delete(int id)
    {
        service.DeletePromotion(id);
        TempData["Message"] = "Promotion Deleted Successfully!!!";
        return Redirect("/Promotion");
    }
    private string SendEmail(string employeeEmail, string employeeName, string designation, DateTime date)
    {
        if (employeeEmail == "")
        {
            return "";
        }

        try
        {
            service.SendPromotionEmail(employeeEmail, employeeName, designation, date);
            return "";
        }
        catch (Exception ex)
        {
            return ex.Message;
        }
    }
}