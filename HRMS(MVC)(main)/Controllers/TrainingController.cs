using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers
{
    public class TrainingController : Controller
    {
        private readonly ITraining service;

        public TrainingController(ITraining service)
        {
            this.service = service;
        }
        public IActionResult Index()
        {
            ViewBag.Trainer = service.GetTrainers();
            ViewBag.TrainingType= service.getTrainingType();
            ViewBag.Users= service.GetUser();
            var training = service.GetTraining();
            return View(training);
        }

        [HttpPost]
        public IActionResult Create(Training tr)
        {
            service.addTraining(tr);
            return RedirectToAction("Index");
        }

        [HttpPost]
        public IActionResult Edit(Training tr)
        {
            service.EditTraining(tr);
            return RedirectToAction("Index");
        }


        public IActionResult Delete(Training tr)
        {
            service.DeleteTraining(tr);
            return RedirectToAction("Index");
        }
    }
}
