using System.Data;
using System.Net;
using System.Net.Mail;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Service
{
    public class TerminationService : ITerminationService
    {
        SqlConnection con;
        IConfiguration config;

        public TerminationService(IConfiguration config)
        {
            this.config = config;
            con = new SqlConnection(config.GetConnectionString("Hrms"));
        }

        public List<Termination> GetAllTerminations()
        {
            List<Termination> list = new List<Termination>();

            SqlCommand cmd = new SqlCommand("GetTerminations", con);
            cmd.CommandType = CommandType.StoredProcedure;

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                Termination t = new Termination();
                t.TerminationId = int.Parse(dr["TerminationId"].ToString()!);
                t.UserId = int.Parse(dr["UserID"].ToString()!);
                t.EmployeeName = dr["EmployeeName"].ToString()!;
                t.ProfilePicture = dr["ProfilePicture"].ToString()!;
                t.TerminationType = dr["TerminationType"].ToString()!;
                t.NoticeDate = DateTime.Parse(dr["NoticeDate"].ToString()!);
                t.ResignDate = DateTime.Parse(dr["ResignDate"].ToString()!);
                t.Reason = dr["Reason"].ToString()!;
                list.Add(t);
            }
            dr.Close();
            con.Close();

            return list;
        }

        public Termination GetTerminationById(int id)
        {
            Termination t = new Termination();

            SqlCommand cmd = new SqlCommand("GetTerminationById", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TerminationId", id);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                t.TerminationId = int.Parse(dr["TerminationId"].ToString()!);
                t.UserId = int.Parse(dr["UserID"].ToString()!);
                t.TerminationType = dr["TerminationType"].ToString()!;
                t.NoticeDate = DateTime.Parse(dr["NoticeDate"].ToString()!);
                t.ResignDate = DateTime.Parse(dr["ResignDate"].ToString()!);
                t.Reason = dr["Reason"].ToString()!;
            }
            dr.Close();
            con.Close();

            return t;
        }

        public void AddTermination(Termination termination)
        {
            SqlCommand cmd = new SqlCommand("InsertTermination", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@UserID", termination.UserId);
            cmd.Parameters.AddWithValue("@TerminationType", termination.TerminationType);
            cmd.Parameters.AddWithValue("@NoticeDate", termination.NoticeDate);
            cmd.Parameters.AddWithValue("@ResignDate", termination.ResignDate);
            cmd.Parameters.AddWithValue("@Reason", termination.Reason);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public void UpdateTermination(Termination termination)
        {
            SqlCommand cmd = new SqlCommand("UpdateTermination", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TerminationId", termination.TerminationId);
            cmd.Parameters.AddWithValue("@UserID", termination.UserId);
            cmd.Parameters.AddWithValue("@TerminationType", termination.TerminationType);
            cmd.Parameters.AddWithValue("@NoticeDate", termination.NoticeDate);
            cmd.Parameters.AddWithValue("@ResignDate", termination.ResignDate);
            cmd.Parameters.AddWithValue("@Reason", termination.Reason);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public void DeleteTermination(int id)
        {
            SqlCommand cmd = new SqlCommand("DeleteTermination", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@TerminationId", id);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public DataTable GetEmployees()
        {
            SqlDataAdapter da = new SqlDataAdapter("GetEmployees", con);
            da.SelectCommand.CommandType = CommandType.StoredProcedure;

            DataTable dt = new DataTable();
            da.Fill(dt);
            return dt;
        }

        public string GetEmployeeEmail(int userId)
        {
            string email = "";

            SqlCommand cmd = new SqlCommand("SELECT Email FROM [User] WHERE UserId = @UserId", con);
            cmd.Parameters.AddWithValue("@UserId", userId);

            con.Open();
            object? result = cmd.ExecuteScalar();
            con.Close();

            if (result != null && result != DBNull.Value)
            {
                email = result.ToString()!;
            }

            return email;
        }

        public void SendTerminationEmail(string employeeEmail, string employeeName,
            string terminationType, DateTime noticeDate, DateTime resignDate, string reason)
        {
            string? senderEmail = config["Email:Address"];
            string? senderPassword = config["Email:AppPassword"];

            if (string.IsNullOrWhiteSpace(senderEmail))
                throw new Exception("SMTP sender email is missing.");

            if (string.IsNullOrWhiteSpace(senderPassword))
                throw new Exception("SMTP password is missing.");

            if (string.IsNullOrWhiteSpace(employeeEmail))
                throw new Exception("Employee receiver email is missing.");

            using (MailMessage mail = new MailMessage(senderEmail.Trim(), employeeEmail.Trim()))
            using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
            {
                mail.Subject = "Employment Termination Notification";

                mail.Body = "Dear " + employeeName + ",\n\n" +
                            "This is to inform you that your employment has been marked for termination by the HR Department.\n\n" +
                            "Termination Type: " + terminationType + "\n" +
                            "Notice Date: " + noticeDate.ToString("dd-MM-yyyy") + "\n" +
                            "Termination Date: " + resignDate.ToString("dd-MM-yyyy") + "\n" +
                            "Reason: " + reason + "\n\n" +
                            "For further information, please contact the HR Department.\n\n" +
                            "Best Regards,\nHR Department";

                smtp.Credentials = new NetworkCredential(senderEmail.Trim(), senderPassword);
                smtp.EnableSsl = true;
                smtp.Send(mail);
            }
        }
    }
}