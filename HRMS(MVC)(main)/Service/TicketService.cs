using System.Data;
using Microsoft.Data.SqlClient;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Service
{
    public class TicketService : ITicketService
    {
        SqlConnection con;

        public TicketService(IConfiguration config)
        {
            con = new SqlConnection(config.GetConnectionString("Hrms"));
        }

        public List<Ticket> GetTickets(string mode, int userId)
        {
            List<Ticket> list = new List<Ticket>();
            SqlCommand cmd = new SqlCommand("GetTickets", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@Mode", mode);
            cmd.Parameters.AddWithValue("@UserId", userId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                Ticket t = new Ticket();
                t.TicketId = int.Parse(dr["TicketId"].ToString());
                t.TicketNo = dr["TicketNo"].ToString();
                if (t.TicketNo == "")
                    t.TicketNo = "TKT-" + (10000 + t.TicketId);
                t.Subject = dr["Subject"].ToString();
                t.Description = dr["TicketDescription"].ToString();
                t.Priority = dr["Priority"].ToString();
                t.Status = dr["Status"].ToString();
                t.CommentCount = int.Parse(dr["CommentCount"].ToString());

                DateTime created = DateTime.Parse(dr["CreatedAt"].ToString());
                t.CreatedAt = created.ToString("dd MMM yyyy");
                t.UpdatedText = GetUpdatedText(created);

                t.RaisedByName = dr["RaisedByName"].ToString();
                if (t.RaisedByName == "")
                    t.RaisedByName = "-";
                t.AssignedToName = dr["AssignedToName"].ToString();
                if (t.AssignedToName == "")
                    t.AssignedToName = "Not assigned";
                t.AssignedByName = dr["AssignedByName"].ToString();
                if (t.AssignedByName == "")
                    t.AssignedByName = "-";

                list.Add(t);
            }
            dr.Close();
            con.Close();
            return list;
        }

        public Ticket GetTicketById(int ticketId)
        {
            Ticket t = new Ticket();
            SqlCommand cmd = new SqlCommand("GetTicketById", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                t.TicketId = int.Parse(dr["TicketId"].ToString());
                t.TicketNo = dr["TicketNo"].ToString();
                if (t.TicketNo == "")
                    t.TicketNo = "TKT-" + (10000 + t.TicketId);
                t.Subject = dr["Subject"].ToString();
                t.Description = dr["TicketDescription"].ToString();
                t.Priority = dr["Priority"].ToString();
                t.Status = dr["Status"].ToString();
                t.CommentCount = int.Parse(dr["CommentCount"].ToString());

                if (dr["RaisedBy"].ToString() != "")
                    t.RaisedBy = int.Parse(dr["RaisedBy"].ToString());
                if (dr["AssignedTo"].ToString() != "")
                    t.AssignedTo = int.Parse(dr["AssignedTo"].ToString());

                DateTime created = DateTime.Parse(dr["CreatedAt"].ToString());
                t.UpdatedText = GetUpdatedText(created);
                t.CreatedAt = GetDate(dr["CreatedAt"].ToString());
                t.AssignedDate = GetDate(dr["AssignedDate"].ToString());
                t.StartedDate = GetDate(dr["StartedDate"].ToString());
                t.ResolvedDate = GetDate(dr["ResolvedDate"].ToString());
                t.ClosedDate = GetDate(dr["ClosedDate"].ToString());

                t.RaisedByName = dr["RaisedByName"].ToString();
                if (t.RaisedByName == "")
                    t.RaisedByName = "-";
                t.AssignedToName = dr["AssignedToName"].ToString();
                if (t.AssignedToName == "")
                    t.AssignedToName = "Not assigned";
                t.AssignedByName = dr["AssignedByName"].ToString();
                if (t.AssignedByName == "")
                    t.AssignedByName = "-";
            }
            dr.Close();
            con.Close();
            return t;
        }


        public int InsertTicket(Ticket t)
        {
            SqlCommand cmd = new SqlCommand("InsertTicket", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@Subject", t.Subject);
            cmd.Parameters.AddWithValue("@Description", t.Description);
            cmd.Parameters.AddWithValue("@Priority", t.Priority);
            cmd.Parameters.AddWithValue("@RaisedBy", t.RaisedBy);

            con.Open();
            int newId = int.Parse(cmd.ExecuteScalar().ToString());
            con.Close();
            return newId;
        }


        public string GetNextTicketNo()
        {
            SqlCommand cmd = new SqlCommand("GetNextTicketNo", con);
            cmd.CommandType = CommandType.StoredProcedure;

            con.Open();
            string nextNo = cmd.ExecuteScalar().ToString();
            con.Close();
            return nextNo;
        }

        public void AssignTicketByAdmin(int ticketId, int assignedTo, string comment, int actorId)
        {
            SqlCommand cmd = new SqlCommand("AssignTicketByAdmin", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@AssignedTo", assignedTo);
            cmd.Parameters.AddWithValue("@Comment", comment);
            cmd.Parameters.AddWithValue("@ActorId", actorId);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public List<TicketEmployee> GetAssignableEmployees(int ticketId, int actorId)
        {
            List<TicketEmployee> list = new List<TicketEmployee>();
            SqlCommand cmd = new SqlCommand("GetAssignableEmployees", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@ActorId", actorId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                TicketEmployee e = new TicketEmployee();
                e.UserId = int.Parse(dr["UserId"].ToString());
                e.EmployeeName = dr["EmployeeName"].ToString();
                list.Add(e);
            }
            dr.Close();
            con.Close();
            return list;
        }


        public void AssignTicketByManager(int ticketId, int assignedTo, string comment, int actorId)
        {
            SqlCommand cmd = new SqlCommand("AssignTicketByManager", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@AssignedTo", assignedTo);
            cmd.Parameters.AddWithValue("@Comment", comment);
            cmd.Parameters.AddWithValue("@ActorId", actorId);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }
        public void StartWork(int ticketId, int userId)
        {
            SqlCommand cmd = new SqlCommand("StartTicketWork", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@UserId", userId);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }


        public void ResolveTicket(int ticketId, int resolvedBy, string solution, string notes)
        {
            SqlCommand cmd = new SqlCommand("ResolveTicket", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@ResolvedBy", resolvedBy);
            cmd.Parameters.AddWithValue("@Solution", solution);
            cmd.Parameters.AddWithValue("@Notes", notes);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public TicketResolution GetResolution(int ticketId)
        {
            TicketResolution r = new TicketResolution();
            SqlCommand cmd = new SqlCommand("GetTicketResolution", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                r.Solution = dr["Solution"].ToString();
                r.ResolutionNotes = dr["ResolutionNotes"].ToString();
                r.ResolvedDate = GetDate(dr["ResolvedDate"].ToString());
                r.ResolvedByName = dr["ResolvedByName"].ToString();
            }
            dr.Close();
            con.Close();
            return r;
        }


        public void CloseTicket(int ticketId, int userId)
        {
            SqlCommand cmd = new SqlCommand("CloseTicket", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@UserId", userId);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }


        public void ReopenTicket(int ticketId, int userId, string remarks)
        {
            SqlCommand cmd = new SqlCommand("ReopenTicket", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@UserId", userId);
            cmd.Parameters.AddWithValue("@Remarks", remarks);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public List<TicketReply> GetReplies(int ticketId)
        {
            List<TicketReply> list = new List<TicketReply>();
            SqlCommand cmd = new SqlCommand("GetTicketReplies", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                TicketReply r = new TicketReply();
                r.ReplyId = int.Parse(dr["ReplyId"].ToString());
                r.ReplyMessage = dr["ReplyMessage"].ToString();
                r.RepliedBy = dr["RepliedBy"].ToString();
                r.RepliedAt = DateTime.Parse(dr["RepliedAt"].ToString()).ToString("dd-MM-yyyy HH:mm");
                list.Add(r);
            }
            dr.Close();
            con.Close();
            return list;
        }

        public void InsertAttachment(int ticketId, string fileName, string filePath, int uploadedBy)
        {
            SqlCommand cmd = new SqlCommand("InsertTicketAttachment", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@FileName", fileName);
            cmd.Parameters.AddWithValue("@FilePath", filePath);
            cmd.Parameters.AddWithValue("@UploadedBy", uploadedBy);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public List<TicketAttachment> GetAttachments(int ticketId)
        {
            List<TicketAttachment> list = new List<TicketAttachment>();
            SqlCommand cmd = new SqlCommand("GetTicketAttachments", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                TicketAttachment a = new TicketAttachment();
                a.AttachmentId = int.Parse(dr["AttachmentId"].ToString());
                a.FileName = dr["FileName"].ToString();
                a.FilePath = dr["FilePath"].ToString();
                a.UploadedDate = GetDate(dr["UploadedDate"].ToString());
                list.Add(a);
            }
            dr.Close();
            con.Close();
            return list;
        }

        public List<TicketHistory> GetHistory(int ticketId)
        {
            List<TicketHistory> list = new List<TicketHistory>();
            SqlCommand cmd = new SqlCommand("GetTicketHistory", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                TicketHistory h = new TicketHistory();
                h.OldStatus = dr["OldStatus"].ToString();
                if (h.OldStatus == "")
                    h.OldStatus = "-";
                h.NewStatus = dr["NewStatus"].ToString();
                h.ChangedDate = GetDate(dr["ChangedDate"].ToString());
                h.ChangedByName = dr["ChangedByName"].ToString();
                h.Remarks = dr["Remarks"].ToString();
                list.Add(h);
            }
            dr.Close();
            con.Close();
            return list;
        }


        private string GetUpdatedText(DateTime created)
        {
            int hours = (int)(DateTime.Now - created).TotalHours;
            return "Updated " + hours + " hours ago";
        }


        private string GetDate(string value)
        {
            if (value == "")
                return "";
            return DateTime.Parse(value).ToString("dd-MMM-yyyy hh:mm tt");
        }

        public void AddReply(int ticketId, int userId, string message)
        {
            SqlCommand cmd = new SqlCommand("AddTicketReply", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TicketId", ticketId);
            cmd.Parameters.AddWithValue("@UserId", userId);
            cmd.Parameters.AddWithValue("@Message", message);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }
    }
}
