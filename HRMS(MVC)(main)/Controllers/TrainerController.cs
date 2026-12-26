using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Controllers
{
    public class TrainerController : Controller
    {
        private readonly ITrainer service;
        public TrainerController(ITrainer service)
        {
            this.service = service;
        }
        public IActionResult Index()
        {
            ViewBag.Roles = service.GetRole();

            var trainers = service.GetTrainers();

            return View(trainers);
        }

        [HttpPost]
        public IActionResult Create(Trainer t, IFormFile ProfilePicture)
        {
            if (ProfilePicture != null)
            {
                string path = "wwwroot/ProfilePicture/" + ProfilePicture.FileName;

                var file = new FileStream(path, FileMode.Create);
                ProfilePicture.CopyTo(file);
                file.Close();

                t.ProfilePicture = "/ProfilePicture/" + ProfilePicture.FileName;
            }


            string msg = service.addtrainer(t);
            TempData["Message"]= msg;
            return RedirectToAction("Index"); 
        }

        [HttpPost]
        public IActionResult Edit(Trainer t, IFormFile newProfilePicture)
        {
            if (newProfilePicture != null && newProfilePicture .Length> 0)
            {
                string path = "wwwroot/ProfilePicture/" + newProfilePicture.FileName;
                var file = new FileStream(path, FileMode.Create);
                newProfilePicture.CopyTo(file);

                t.ProfilePicture = "/ProfilePicture/" + newProfilePicture.FileName;
            }

            service.EditTrainer(t);
            
            return RedirectToAction("Index");
        
        }

        public IActionResult Delete(Trainer t)
        {
            service.DeleteTrainer(t);
            return RedirectToAction("Index");
        
        }

       

    }
}
