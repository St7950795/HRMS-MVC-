using System.Security.Claims;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Admin")]
[Route("Admin/Tickets")]
public class AdminTicketsController : Controller
{
    private readonly ITicketService ticketService;

    public AdminTicketsController(ITicketService ticketService)
    {
        this.ticketService = ticketService;
    }

    private int GetUserId()
    {
        string? idText = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (idText == null)
        {
            return 0;
        }
        return int.Parse(idText);
    }

    [HttpGet("")]
    public IActionResult Index()
    {
        List<Ticket> list = ticketService.GetTickets("All", 0);

        int inProgress = 0;
        int high = 0;
        int low = 0;
        foreach (Ticket t in list)
        {
            if (t.Status == "In Progress") { inProgress++; }
            if (t.Priority == "High") { high++; }
            if (t.Priority == "Low") { low++; }
        }

        Dictionary<string, int> status = new Dictionary<string, int>();
        status.Add("Open", 0);
        status.Add("Assigned", 0);
        status.Add("In Progress", 0);
        status.Add("Resolved", 0);
        status.Add("Closed", 0);
        status.Add("Reopened", 0);

        foreach (Ticket t in list)
        {
            if (status.ContainsKey(t.Status))
            {
                status[t.Status] = status[t.Status] + 1;
            }
        }

        ViewBag.Total = list.Count;
        ViewBag.InProgress = inProgress;
        ViewBag.High = high;
        ViewBag.Low = low;
        ViewBag.StatusCount = status;

        return View(list);
    }

    [HttpGet("Details")]
    public IActionResult DetailsLatest()
    {
        List<Ticket> all = ticketService.GetTickets("All", 0);
        if (all.Count == 0)
        {
            return Redirect("/Admin/Tickets");
        }

        int ticketId = all[0].TicketId;
        foreach (Ticket t in all)
        {
            if (t.Status == "Open")
            {
                ticketId = t.TicketId;
                break;
            }
        }

        return Redirect("/Admin/Tickets/Details/" + ticketId);
    }

    [HttpGet("Details/{id:int}")]
    public IActionResult Details(int id)
    {
        Ticket ticket = ticketService.GetTicketById(id);

        if (ticket.TicketId == 0)
        {
            return Redirect("/Admin/Tickets");
        }

      
        ViewBag.ShowAssign = (ticket.Status == "Open");

        List<TicketEmployee> employees = new List<TicketEmployee>();
        if (ticket.Status == "Open")
        {
            employees = ticketService.GetAssignableEmployees(id, GetUserId());
        }
        ViewBag.Employees = employees;

        TicketResolution resolution = ticketService.GetResolution(id);
        ViewBag.HasSolution = (resolution.Solution != null && resolution.Solution != "");
        ViewBag.Resolution = resolution;
        ViewBag.Files = ticketService.GetAttachments(id);
        ViewBag.Replies = ticketService.GetReplies(id);
        ViewBag.History = ticketService.GetHistory(id);

        return View(ticket);
    }

   
    [HttpPost("Assign/{id:int}")]
    public IActionResult Assign(int id, int assignedTo, string? comment)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        if (ticket.TicketId == 0)
        {
            return Redirect("/Admin/Tickets");
        }

        if (ticket.Status != "Open")
        {
            return GoBackWithError(id, "This ticket is already assigned");
        }

        if (assignedTo == 0)
        {
            return GoBackWithError(id, "Select an employee to assign the ticket to.");
        }

       
        bool valid = false;
        foreach (TicketEmployee emp in ticketService.GetAssignableEmployees(id, userId))
        {
            if (emp.UserId == assignedTo)
            {
                valid = true;
            }
        }
        if (!valid)
        {
            return GoBackWithError(id, "This employee cannot be selected.");
        }

        if (comment == null) { comment = ""; }
        comment = comment.Trim();
        if (comment.Length > 500)
        {
            return GoBackWithError(id, "The comment can be up to 500 characters.");
        }

       
        ticketService.AssignTicketByAdmin(id, assignedTo, comment, userId);

        return GoBack(id, "Ticket Assigned Successfully!!!");
    }

   
    private IActionResult GoBack(int id, string message)
    {
        TempData["Message"] = message;
        return Redirect("/Admin/Tickets/Details/" + id);
    }

    private IActionResult GoBackWithError(int id, string message)
    {
        TempData["Error"] = message;
        return Redirect("/Admin/Tickets/Details/" + id);
    }
}