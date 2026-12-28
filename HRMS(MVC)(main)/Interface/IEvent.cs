using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IEvent
    {        

        List<EventType> GetEventTypes();
        string AddEventType(EventType et);
        void EditEventType(EventType et);
        void DeleteEventType(EventType et);

        string AddEvent(Event e);

        List<Event> GetEvents();

        void EditEventlist(Event e);
        void DeleteEventlist(Event e);
    }
}
