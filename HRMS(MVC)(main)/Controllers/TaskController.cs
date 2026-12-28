using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Admin,Manager")]
    public class TaskController : Controller
    {
        private readonly ITaskService _taskService;
        private readonly IWebHostEnvironment _environment;

        public TaskController(
            ITaskService taskService,
            IWebHostEnvironment environment)
        {
            _taskService = taskService;
            _environment = environment;
        }

        [HttpGet]
        public IActionResult Index(
            string priority = "All",
            DateTime? dueDate = null,
            int? projectId = null,
            string status = "All")
        {
            var model = new TaskViewModel
            {
                Projects = _taskService.GetTaskProjects(
                    priority, dueDate),

                Tasks = _taskService.GetTasks(),

                Priority = priority,
                DueDate = dueDate,
                ProjectId = projectId,
                Status = status
            };

            if (projectId.HasValue)
            {
                model.Projects.RemoveAll(
                    p => p.ProjectId != projectId.Value);
            }

            if (status != "All")
            {
                model.Tasks.RemoveAll(
                    t => t.Status != status);
            }

            return View(model);
        }

        [HttpGet]
        public IActionResult AddTask(int? projectId = null)
        {
            var model = new TaskForm
            {
                ProjectId = projectId,
                Projects = _taskService.GetTaskProjects()
            };

            return View(model);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> AddTask(
            [FromForm] TaskForm model)
        {
            model.Projects = _taskService.GetTaskProjects();
            model.FilePath = null;

            if (!ModelState.IsValid)
            {
                return View(model);
            }

            string? uploadedPath = null;

            try
            {
                if (model.File != null && model.File.Length > 0)
                {
                    string extension = Path.GetExtension(
                        model.File.FileName).ToLowerInvariant();

                    string[] allowedExtensions =
                        { ".pdf", ".jpg", ".jpeg", ".png" };

                    if (!Array.Exists(allowedExtensions, x => x == extension))
                    {
                        ModelState.AddModelError("File",
                            "Only PDF, JPG, JPEG and PNG files are allowed.");

                        return View(model);
                    }

                    if (model.File.Length > 5 * 1024 * 1024)
                    {
                        ModelState.AddModelError("File",
                            "File size cannot exceed 5 MB.");

                        return View(model);
                    }

                    string folder = Path.Combine(
                        _environment.ContentRootPath,
                        "App_Data",
                        "TaskUploads");

                    Directory.CreateDirectory(folder);

                    string fileName = Guid.NewGuid() + extension;

                    uploadedPath = Path.Combine(folder, fileName);

                    using (var stream = new FileStream(
                        uploadedPath, FileMode.CreateNew))
                    {
                        await model.File.CopyToAsync(stream);
                    }

                    model.FilePath = $"App_Data/TaskUploads/{fileName}";
                }

                int taskId = _taskService.AddTask(model);

                if (taskId > 0)
                {
                    TempData["Success"] = "Task added successfully.";

                    return RedirectToAction(nameof(Index));
                }

                ModelState.AddModelError("", "Unable to add task.");
            }
            catch (SqlException ex)
                when (ex.Number >= 50001 && ex.Number <= 50005)
            {
                ModelState.AddModelError("", ex.Message);
            }
            catch (SqlException)
            {
                ModelState.AddModelError("",
                    "Database error while adding task.");
            }
            catch (IOException)
            {
                ModelState.AddModelError("",
                    "Unable to upload file.");
            }

            return View(model);
        }
    }
}