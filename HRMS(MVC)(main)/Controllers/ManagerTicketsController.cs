using System.Security.Claims;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Manager")]
[Route("Manager/Tickets")]
public class ManagerTicketsController : Controller
{
    private readonly ITicketService ticketService;

    public ManagerTicketsController(ITicketService ticketService)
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
        List<Ticket> all = ticketService.GetTickets("All", 0);
        List<Ticket> show = new List<Ticket>();

        foreach (Ticket t in all)
        {
            if (t.Status == "Open" || t.Status == "Reopened")
            {
                show.Add(t);
            }
        }

        return View(show);
    }

    [HttpGet("Details")]
    public IActionResult DetailsLatest()
    {
        List<Ticket> all = ticketService.GetTickets("All", 0);
        if (all.Count == 0)
        {
            return Redirect("/Manager/Tickets");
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

        return Redirect("/Manager/Tickets/Details/" + ticketId);
    }

    [HttpGet("Details/{id:int}")]
    public IActionResult Details(int id)
    {
        Ticket ticket = ticketService.GetTicketById(id);

        if (ticket.TicketId == 0)
        {
            return Redirect("/Manager/Tickets");
        }

        ViewBag.ShowAssign = (ticket.Status == "Open");
        ViewBag.ShowContinue = (ticket.Status == "Reopened");
        ViewBag.ShowInfo = (ticket.Status != "Open" && ticket.Status != "Reopened");

       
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
            return Redirect("/Manager/Tickets");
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

        ticketService.AssignTicketByManager(id, assignedTo, comment, userId);

        return GoBack(id, "Ticket Assigned Successfully!!!");
    }

    [HttpPost("Continue/{id:int}")]
    public IActionResult Continue(int id)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        if (ticket.TicketId == 0)
        {
            return Redirect("/Manager/Tickets");
        }

        if (ticket.Status != "Reopened")
        {
            return GoBackWithError(id, "This ticket is not reopened");
        }

       
        ticketService.StartWork(id, userId);

        return GoBack(id, "Work Started!!!");
    }

    private IActionResult GoBack(int id, string message)
    {
        TempData["Message"] = message;
        return Redirect("/Manager/Tickets/Details/" + id);
    }

    private IActionResult GoBackWithError(int id, string message)
    {
        TempData["Error"] = message;
        return Redirect("/Manager/Tickets/Details/" + id);
    }
}