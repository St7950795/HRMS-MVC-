using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers
{
    public class EventTypeController : Controller
    {
        private readonly IEvent service;
        public EventTypeController(IEvent service)
        {
            this.service = service;
        }
        public IActionResult Index()
        {
            var eventtype = service.GetEventTypes();
            return View(eventtype);
        }

        [HttpPost]
        public IActionResult Create(EventType et)
        {
            string msg=service.AddEventType(et);
            TempData["Message"] = msg;
            return RedirectToAction("Index");
        
        }

        [HttpPost]
        public IActionResult Edit(EventType et)
        {
            service.EditEventType(et);
            return RedirectToAction("Index");
        }

        public IActionResult Delete(EventType et)
        {
            service.DeleteEventType(et);
            return RedirectToAction("Index");
        }
    }
}
