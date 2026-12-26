using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Controllers
{
    [Authorize(Roles = "Admin,Manager")]
    public class ProjectController : Controller
    {
        private readonly IProjectService _projectService;
        private readonly IWebHostEnvironment _environment;

        public ProjectController(
            IProjectService projectService,
            IWebHostEnvironment environment)
        {
            _projectService = projectService;
            _environment = environment;
        }

        // PROJECT LIST
        [HttpGet]
        public IActionResult ProjectList()
        {
            var projects = _projectService.GetProjects();

            return View(projects);
        }

        // PROJECT GRID
        [HttpGet]
        public IActionResult ProjectGrid()
        {
            var projects = _projectService.GetProjects();

            return View(projects);
        }

        // ADD PROJECT - GET
        [HttpGet]
        public IActionResult AddProject()
        {
            var model = new ProjectForm
            {
                TeamMembers = _projectService.GetTeamMembers(),
                Status = "Active"
            };

            return View(model);
        }

        // ADD PROJECT - POST
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> AddProject(
            [FromForm] ProjectForm model)
        {
            model.ProjectId = null;

            return await SaveProjectForm(model);
        }

        // EDIT PROJECT - GET
        [HttpGet]
        public IActionResult EditProject(int id)
        {
            var model = _projectService.GetProjectForEdit(id);

            if (model == null)
            {
                return NotFound();
            }

            model.TeamMembers =
                _projectService.GetTeamMembers(id);

            foreach (var member in model.TeamMembers)
            {
                if (member.IsSelected)
                {
                    model.SelectedMembers.Add(member.UserId);
                }
            }

            return View("AddProject", model);
        }

        // EDIT PROJECT - POST
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> EditProject(
            [FromRoute] int id,
            [FromForm] ProjectForm model)
        {
            if (id <= 0 || model.ProjectId != id)
            {
                return BadRequest();
            }

            model.ProjectId = id;

            return await SaveProjectForm(model);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult DeleteProject(int id)
        {
            try
            {
                int result = _projectService.DeleteProject(id);

                switch (result)
                {
                    case 1:
                        TempData["Success"] =
                            "Project deleted successfully.";
                        break;

                    case -1:
                        TempData["Error"] =
                            "Cannot delete project because tasks are assigned.";
                        break;

                    case -2:
                        TempData["Error"] =
                            "Cannot delete project because TaskBoard records exist.";
                        break;

                    case -3:
                        TempData["Error"] =
                            "Cannot delete project because timesheet records exist.";
                        break;

                    case 0:
                        TempData["Error"] =
                            "Cannot delete this project. It may have existing tasks or progress records.";
                        break;

                    default:
                        TempData["Error"] =
                            "Unable to delete project.";
                        break;
                }
            }
            catch (SqlException)
            {
                TempData["Error"] =
                    "A database error occurred while deleting the project.";
            }

            return RedirectToAction(nameof(ProjectList));
        }

        // COMMON SAVE METHOD
        private async Task<IActionResult> SaveProjectForm(
            ProjectForm model)
        {
            model.LogoPath = null;
            model.FilePath = null;

            model.TeamMembers =
                _projectService.GetTeamMembers(model.ProjectId);

            foreach (var member in model.TeamMembers)
            {
                member.IsSelected =
                    model.SelectedMembers.Contains(member.UserId);
            }

            // Date validation
            if (model.EndDate < model.StartDate)
            {
                ModelState.AddModelError(
                    nameof(model.EndDate),
                    "End date cannot be before start date.");
            }

            // Validate selected employees
            foreach (int memberId in model.SelectedMembers)
            {
                if (!model.TeamMembers.Exists(
                    member => member.UserId == memberId))
                {
                    ModelState.AddModelError(
                        nameof(model.SelectedMembers),
                        "Invalid employee selection.");

                    break;
                }
            }

            if (!ModelState.IsValid)
            {
                return View("AddProject", model);
            }

            try
            {
                // Upload project logo
                if (model.Logo != null && model.Logo.Length > 0)
                {
                    model.LogoPath = await UploadFile(
                        model.Logo, "logos");
                }

                // Upload project attachment
                if (model.File != null && model.File.Length > 0)
                {
                    model.FilePath = await UploadFile(
                        model.File, "files");
                }

                _projectService.SaveProject(model);

                TempData["Success"] = model.ProjectId == null
                    ? "Project added successfully."
                    : "Project updated successfully.";

                return RedirectToAction(nameof(ProjectList));
            }
            catch (InvalidDataException ex)
            {
                ModelState.AddModelError("", ex.Message);
            }
            catch (SqlException ex) when (ex.Number == 50001)
            {
                ModelState.AddModelError("",
                    "End date must be on or after start date.");
            }
            catch (SqlException ex) when (ex.Number == 50002)
            {
                return NotFound();
            }
            catch (SqlException)
            {
                ModelState.AddModelError("",
                    "Unable to save project. Please try again.");
            }
            catch (IOException)
            {
                ModelState.AddModelError("",
                    "Unable to upload the file.");
            }

            return View("AddProject", model);
        }

        // FILE UPLOAD METHOD
        private async Task<string> UploadFile(
            IFormFile file, string folderName)
        {
            const long maxSize = 5 * 1024 * 1024;

            if (file.Length > maxSize)
            {
                throw new InvalidDataException(
                    "File size cannot exceed 5 MB.");
            }

            string extension = Path.GetExtension(file.FileName)
                .ToLowerInvariant();

            string[] allowedExtensions = folderName == "logos"
                ? new[] { ".jpg", ".jpeg", ".png" }
                : new[] { ".pdf", ".jpg", ".jpeg", ".png" };

            if (!Array.Exists(
                allowedExtensions, ext => ext == extension))
            {
                throw new InvalidDataException(
                    "Invalid file format.");
            }

            string uploadFolder = Path.Combine(
                _environment.ContentRootPath,
                "App_Data",
                "ProjectUploads",
                folderName);

            Directory.CreateDirectory(uploadFolder);

            string fileName = Guid.NewGuid().ToString()
                + extension;

            string fullPath = Path.Combine(
                uploadFolder, fileName);

            using var stream = new FileStream(
                fullPath, FileMode.CreateNew);

            await file.CopyToAsync(stream);

            return $"App_Data/ProjectUploads/{folderName}/{fileName}";
        }
    }
}