using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Service
{
    public class EventService : IEvent
    {
        SqlConnection conn;

        public EventService(IConfiguration configuration)
        {
            string cnf = configuration.GetConnectionString("Hrms");
            conn = new SqlConnection(cnf);
            conn.Open();
        }


        public string AddEventType(EventType et)
        {
            string q = $"execute sp_addEventType '{et.Name}','{et.Color}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }

        public List<EventType> GetEventTypes()
        {
            List<EventType> et = new List<EventType>();
            string q = "execute sp_fetcheventType";
            SqlCommand cmd = new SqlCommand(q, conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["Eventypeid"].ToString());
                string type = rdr["Eventtypename"].ToString();
                string color = rdr["Eventcolor"].ToString();

                var e = new EventType()
                {
                    Id = id,
                    Name = type,
                    Color = color
                };
                et.Add(e);
            }
            rdr.Close();
            return et;
        }

        public void DeleteEventType(EventType et)
        {
            string q = $"execute sp_deleteEventType '{et.Id}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
        }

        public void EditEventType(EventType et)
        {
            string q = $"execute sp_editEventType '{et.Id}','{et.Name}','{et.Color}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
        }

        public string AddEvent(Event e)
        {
            string q = $"execute sp_addEvents '{e.Eventtitle}','{e.date}','{e.Eventypeid}','{e.status}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }

        public List<Event> GetEvents()
        {
            List<Event> e = new List<Event>();

            string q = "execute sp_fetchevents";
            SqlCommand cmd = new SqlCommand(q, conn);

            SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                int id = int.Parse(rdr["Eventid"].ToString());
                string name = rdr["Eventtitle"].ToString();
                string date = rdr["date"].ToString();
                string etname = rdr["Eventtypename"].ToString();
                string color = rdr["Eventcolor"].ToString();
                string status = rdr["status"].ToString();

                var e1 = new Event()
                {
                    Eventid = id,
                    Eventtitle = name,
                    date = date,
                    EventTypeName = etname,
                    EventColor = color,
                    status = status
                };

                e.Add(e1);
            }

            rdr.Close();
            
            return e;
        }

        public void EditEventlist(Event e)
        {
            string q = $"execute sp_Editeventlist '{e.Eventid}','{e.Eventtitle}','{e.date}','{e.Eventypeid}','{e.status}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        public void DeleteEventlist(Event e)
        {
            string q = $"execute sp_DeleteEventlist '{e.Eventid}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
        }
    }
}
