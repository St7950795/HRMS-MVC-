using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Mvc;

namespace HRMS_MVC__main_.Controllers
{
    public class EventController : Controller
    {
        private readonly IEvent service;

        public EventController(IEvent service)
        {
            this.service = service;
        }
        public IActionResult Index()
        {
            var events = service.GetEvents();

            ViewBag.EventTypes = service.GetEventTypes();

            return View(events);
        }

        public IActionResult create(Event e)
        {
            string msg=service.AddEvent(e);
            TempData["Message"] = msg;
            return RedirectToAction("Index");
        }


        public IActionResult Eventlist()
        {
            var events = service.GetEvents();
            ViewBag.EventTypes = service.GetEventTypes();
            return View(events);
        }

        [HttpPost]
        public IActionResult Edit(Event e)
        {
            service.EditEventlist(e);
            return RedirectToAction("Eventlist");
        }

        public IActionResult Delete(Event e)
        {
            service.DeleteEventlist(e);
            return RedirectToAction("Index");
        }

        public IActionResult EmployeeCalendar()
        {
            var events = service.GetEvents();

            return View(events);
        }
    }
}
