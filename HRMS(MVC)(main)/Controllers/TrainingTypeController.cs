using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.VisualBasic;

namespace HRMS_MVC__main_.Controllers
{
    public class TrainingTypeController : Controller
    {
        private readonly ITrainingType service;

        public TrainingTypeController(ITrainingType service)
        {
            this.service = service;
        }
        public IActionResult Index()
        {
            var trainingtype = service.getTrainingType();
            return View(trainingtype);
        }

        [HttpPost]
        public IActionResult AddTrainingType(TrainingType tt)
        {
            string msg = service.addTrainingType(tt);
            TempData["Message"] = msg;
            return RedirectToAction("Index");
        }

        [HttpPost]
        public IActionResult Edit(TrainingType tt)
        {
            service.EditTrainingType(tt);
            return RedirectToAction("Index");
        }


        public IActionResult Delete(TrainingType tt)
        {
            service.DeleteTrainingType(tt);
            return RedirectToAction("Index");
        }
       
    }
}
