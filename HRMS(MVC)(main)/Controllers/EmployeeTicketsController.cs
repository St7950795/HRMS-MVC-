using System.Security.Claims;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers;

[Authorize(Roles = "Employee")]
[Route("Employee/Tickets")]
public class EmployeeTicketsController : Controller
{
    private readonly ITicketService ticketService;
    private readonly IWebHostEnvironment env;

    public EmployeeTicketsController(ITicketService ticketService, IWebHostEnvironment env)
    {
        this.ticketService = ticketService;
        this.env = env;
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
    public IActionResult Index(string view = "Raised")
    {
        if (view != "Assigned")
        {
            view = "Raised";
        }

        List<Ticket> list = ticketService.GetTickets(view, GetUserId());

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

        ViewBag.View = view;
        ViewBag.Total = list.Count;
        ViewBag.InProgress = inProgress;
        ViewBag.High = high;
        ViewBag.Low = low;
        ViewBag.StatusCount = status;
        ViewBag.NextNo = ticketService.GetNextTicketNo();

        return View(list);
    }


    [HttpPost("Create")]
    public IActionResult Create(string? subject, string? description, string? priority, IFormFile? attachment)
    {
        int userId = GetUserId();

        if (subject == null) { subject = ""; }
        if (description == null) { description = ""; }
        if (priority == null) { priority = ""; }

        subject = subject.Trim();
        description = description.Trim();

        if (subject.Length == 0 || subject.Length > 200 || description.Length == 0
            || (priority != "Low" && priority != "Medium" && priority != "High"))
        {
            TempData["Error"] = "Enter a subject (up to 200 characters), a description and a priority.";
            return Redirect("/Employee/Tickets?view=Raised");
        }

        if (attachment != null && attachment.Length > 0)
        {
            string fileError = CheckFile(attachment);
            if (fileError != "")
            {
                TempData["Error"] = fileError;
                return Redirect("/Employee/Tickets?view=Raised");
            }
        }

        Ticket t = new Ticket();
        t.Subject = subject;
        t.Description = description;
        t.Priority = priority;
        t.RaisedBy = userId;

        int newTicketId = ticketService.InsertTicket(t);

        if (attachment != null && attachment.Length > 0)
        {
            string savedName = SaveFile(attachment);
            ticketService.InsertAttachment(newTicketId, Path.GetFileName(attachment.FileName),
                "uploads/tickets/" + savedName, userId);
        }

        TempData["Message"] = "Ticket TKT-" + (10000 + newTicketId) + " Raised Successfully!!!";
        return Redirect("/Employee/Tickets?view=Raised");
    }

    [HttpGet("Details")]
    public IActionResult DetailsLatest()
    {
        int userId = GetUserId();

        List<Ticket> mine = ticketService.GetTickets("Raised", userId);
        if (mine.Count == 0)
        {
            mine = ticketService.GetTickets("Assigned", userId);
        }

        if (mine.Count == 0)
        {
            return Redirect("/Employee/Tickets");
        }
        return Redirect("/Employee/Tickets/Details/" + mine[0].TicketId);
    }

    [HttpGet("Details/{id:int}")]
    public IActionResult Details(int id)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        if (ticket.TicketId == 0 || (ticket.RaisedBy != userId && ticket.AssignedTo != userId))
        {
            return Redirect("/Employee/Tickets");
        }

        bool isAssignee = (ticket.AssignedTo == userId);
        bool isSender = (ticket.RaisedBy == userId);

        ViewBag.ShowStart = isAssignee && (ticket.Status == "Assigned" || ticket.Status == "Reopened");
        ViewBag.ShowResolve = isAssignee && ticket.Status == "In Progress";
        ViewBag.ShowConfirm = isSender && ticket.Status == "Resolved";
        ViewBag.ShowReply = ticket.Status != "Closed";

        if (isAssignee && !isSender)
        {
            ViewBag.BackView = "Assigned";
        }
        else
        {
            ViewBag.BackView = "Raised";
        }

        TicketResolution resolution = ticketService.GetResolution(id);
        ViewBag.HasSolution = (resolution.Solution != null && resolution.Solution != "");
        ViewBag.Resolution = resolution;
        ViewBag.Files = ticketService.GetAttachments(id);
        ViewBag.Replies = ticketService.GetReplies(id);
        ViewBag.History = ticketService.GetHistory(id);

        return View(ticket);
    }

  
    [HttpPost("Start/{id:int}")]
    public IActionResult Start(int id)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        bool allowed = (ticket.AssignedTo == userId && (ticket.Status == "Assigned" || ticket.Status == "Reopened"));
        if (!allowed)
        {
            return Redirect("/Employee/Tickets");
        }

        ticketService.StartWork(id, userId);
        return GoBack(id, "Work Started!!!");
    }


    [HttpPost("Resolve/{id:int}")]
    public IActionResult Resolve(int id, string? solution, string? notes, IFormFile? attachment)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        bool allowed = (ticket.AssignedTo == userId && ticket.Status == "In Progress");
        if (!allowed)
        {
            return Redirect("/Employee/Tickets");
        }

        if (solution == null) { solution = ""; }
        if (notes == null) { notes = ""; }
        solution = solution.Trim();
        notes = notes.Trim();

        if (solution.Length == 0)
        {
            return GoBackWithError(id, "Enter a solution before resolving the ticket.");
        }

        if (attachment != null && attachment.Length > 0)
        {
            string fileError = CheckFile(attachment);
            if (fileError != "")
            {
                return GoBackWithError(id, fileError);
            }
        }

        ticketService.ResolveTicket(id, userId, solution, notes);

        if (attachment != null && attachment.Length > 0)
        {
            string savedName = SaveFile(attachment);
            ticketService.InsertAttachment(id, Path.GetFileName(attachment.FileName),
                "uploads/tickets/" + savedName, userId);
        }

        return GoBack(id, "Ticket Resolved Successfully!!!");
    }

   
    [HttpPost("Confirm/{id:int}")]
    public IActionResult Confirm(int id)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        bool allowed = (ticket.RaisedBy == userId && ticket.Status == "Resolved");
        if (!allowed)
        {
            return Redirect("/Employee/Tickets");
        }

        ticketService.CloseTicket(id, userId);
        return GoBack(id, "Ticket Closed Successfully!!!");
    }

 
    [HttpPost("Reopen/{id:int}")]
    public IActionResult Reopen(int id, string? remarks)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        bool allowed = (ticket.RaisedBy == userId && ticket.Status == "Resolved");
        if (!allowed)
        {
            return Redirect("/Employee/Tickets");
        }

        if (remarks == null) { remarks = ""; }
        remarks = remarks.Trim();
        if (remarks == "")
        {
            remarks = "Solution not accepted";
        }

        ticketService.ReopenTicket(id, userId, remarks);
        return GoBack(id, "Ticket Reopened!!!");
    }

   
    [HttpPost("Reply/{id:int}")]
    public IActionResult Reply(int id, string? message)
    {
        int userId = GetUserId();
        Ticket ticket = ticketService.GetTicketById(id);

        bool allowed = ((ticket.RaisedBy == userId || ticket.AssignedTo == userId) && ticket.Status != "Closed");
        if (!allowed)
        {
            return Redirect("/Employee/Tickets");
        }

        if (message == null) { message = ""; }
        message = message.Trim();

        if (message.Length == 0)
        {
            return GoBackWithError(id, "Enter a reply before submitting.");
        }
        if (message.Length > 500)
        {
            return GoBackWithError(id, "A reply can be up to 500 characters.");
        }

        ticketService.AddReply(id, userId, message);
        return GoBack(id, "Reply Added Successfully!!!");
    }

   
    private IActionResult GoBack(int id, string message)
    {
        TempData["Message"] = message;
        return Redirect("/Employee/Tickets/Details/" + id);
    }

    private IActionResult GoBackWithError(int id, string message)
    {
        TempData["Error"] = message;
        return Redirect("/Employee/Tickets/Details/" + id);
    }

    private string CheckFile(IFormFile file)
    {
        string extension = Path.GetExtension(file.FileName).ToLower();
        string[] allowed = { ".jpg", ".jpeg", ".png", ".pdf", ".doc", ".docx", ".xls", ".xlsx" };

        if (Array.IndexOf(allowed, extension) < 0)
        {
            return "This file type is not allowed";
        }
        if (file.Length > 5 * 1024 * 1024)
        {
            return "The file is bigger than 5 MB";
        }
        return "";
    }

    private string SaveFile(IFormFile file)
    {
        string folder = Path.Combine(env.WebRootPath, "uploads", "tickets");
        if (!Directory.Exists(folder))
        {
            Directory.CreateDirectory(folder);
        }

        string savedName = DateTime.Now.Ticks.ToString() + "_" + Path.GetFileName(file.FileName);
        string fullPath = Path.Combine(folder, savedName);

        using (FileStream stream = new FileStream(fullPath, FileMode.Create))
        {
            file.CopyTo(stream);
        }
        return savedName;
    }
}