using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Admin,Manager")]
    public class TaskBoardController : Controller
    {
        private readonly ITaskBoardService _taskBoardService;

        public TaskBoardController(ITaskBoardService taskBoardService)
        {
            _taskBoardService = taskBoardService;
        }

        // Task Board Page
        [HttpGet]
        public IActionResult Index(string? searchQuery)
        {
            var projects = _taskBoardService.GetTaskBoardProjects();

            if (!string.IsNullOrWhiteSpace(searchQuery))
            {
                projects = projects
                    .Where(p => p.ProjectName.Contains(
                        searchQuery.Trim(),
                        StringComparison.OrdinalIgnoreCase))
                    .ToList();
            }

            ViewBag.SearchQuery = searchQuery;

            ViewBag.Statuses = new List<string>
            {
                "Pending",
                "Inprogress",
                "Onhold",
                "Completed"
            };

            return View(projects);
        }

        // Add New Board Page
        [HttpGet]
        [HttpGet]
        public IActionResult AddTaskBoard(int? projectId, int? taskId)
        {
            var projects = _taskBoardService.GetActiveProjects();

            ViewBag.Projects = projects;
            ViewBag.Tasks = new List<TaskBoardItem>();

            var model = new TaskBoardForm();

            if (projectId.HasValue && taskId.HasValue)
            {
                if (!projects.Any(p => p.ProjectId == projectId.Value))
                {
                    TempData["error"] = "Project is not active.";
                    return RedirectToAction(nameof(Index));
                }

                var tasks = _taskBoardService
                    .GetTasksByProject(projectId.Value);

                ViewBag.Tasks = tasks;

                var task = tasks.FirstOrDefault(
                    t => t.TaskId == taskId.Value);

                if (task == null)
                    return NotFound();

                model.ProjectId = projectId;
                model.TaskId = taskId;
                model.Percentage = task.Percentage;
                model.DueDate = task.BoardDueDate;
            }

            return View(model);
        }

        // Fetch tasks based on selected project
        [HttpGet]
        public IActionResult GetTasksByProject(int projectId)
        {
            if (projectId <= 0)
                return BadRequest();

            var tasks = _taskBoardService
                .GetTasksByProject(projectId)
                .Select(t => new
                {
                    taskId = t.TaskId,
                    title = t.Title
                });

            return Json(tasks);
        }

        // Save Task Board Progress
        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult AddTaskBoard(TaskBoardForm model)
        {
            var projects = _taskBoardService.GetActiveProjects();

            if (model.ProjectId.HasValue &&
                !projects.Any(p => p.ProjectId == model.ProjectId.Value))
            {
                ModelState.AddModelError(
                    nameof(model.ProjectId),
                    "Please select an active project.");
            }

            if (ModelState.IsValid)
            {
                try
                {
                    _taskBoardService.SaveTaskBoardProgress(model);

                    TempData["success"] =
                        "Task progress saved successfully!";

                    return RedirectToAction(nameof(Index));
                }
                catch (SqlException ex)
                    when (ex.Number is 50001 or 50002 or 50003)
                {
                    ModelState.AddModelError(string.Empty, ex.Message);
                }
            }

            ViewBag.Projects = projects;

            ViewBag.Tasks = model.ProjectId.HasValue
                ? _taskBoardService.GetTasksByProject(model.ProjectId.Value)
                : new List<TaskBoardItem>();

            return View(model);
        }
    }
}