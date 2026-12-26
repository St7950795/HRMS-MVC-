using System.Data;
using System.Net;
using System.Net.Mail;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Service
{
    public class ResignationService : IResignationService
    {
        SqlConnection con;
        IConfiguration config;

        public ResignationService(IConfiguration config)
        {
            this.config = config;
            con = new SqlConnection(config.GetConnectionString("Hrms"));
        }

        public List<Resignation> GetAllResignations()
        {
            List<Resignation> list = new List<Resignation>();

            SqlCommand cmd = new SqlCommand("GetResignations", con);
            cmd.CommandType = CommandType.StoredProcedure;

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                Resignation r = new Resignation();
                r.ResignationId = int.Parse(dr["ResignationId"].ToString());
                r.EmployeeName = dr["EmployeeName"].ToString();
                r.ProfilePicture = dr["ProfilePicture"].ToString();
                r.DepartmentName = dr["DepartmentName"].ToString();
                r.Reason = dr["Reason"].ToString();
                r.NoticeDate = DateTime.Parse(dr["NoticeDate"].ToString());
                r.ResignDate = DateTime.Parse(dr["ResignDate"].ToString());
                list.Add(r);
            }
            dr.Close();
            con.Close();

            return list;
        }

        public Resignation GetResignationById(int id)
        {
            Resignation r = new Resignation();

            SqlCommand cmd = new SqlCommand("GetResignationById", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@ResignationId", id);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                r.ResignationId = int.Parse(dr["ResignationId"].ToString());
                r.UserId = int.Parse(dr["UserID"].ToString());
                r.DepartmentId = int.Parse(dr["DepartmentId"].ToString());
                r.NoticeDate = DateTime.Parse(dr["NoticeDate"].ToString());
                r.ResignDate = DateTime.Parse(dr["ResignDate"].ToString());
                r.Reason = dr["Reason"].ToString();
            }
            dr.Close();
            con.Close();

            return r;
        }

        public void AddResignation(Resignation resignation)
        {
            SqlCommand cmd = new SqlCommand("InsertResignation", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@UserID", resignation.UserId);
            cmd.Parameters.AddWithValue("@DepartmentId", resignation.DepartmentId);
            cmd.Parameters.AddWithValue("@NoticeDate", resignation.NoticeDate);
            cmd.Parameters.AddWithValue("@ResignDate", resignation.ResignDate);
            cmd.Parameters.AddWithValue("@Reason", resignation.Reason);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public void UpdateResignation(Resignation resignation)
        {
            SqlCommand cmd = new SqlCommand("UpdateResignation", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@ResignationId", resignation.ResignationId);
            cmd.Parameters.AddWithValue("@UserID", resignation.UserId);
            cmd.Parameters.AddWithValue("@DepartmentId", resignation.DepartmentId);
            cmd.Parameters.AddWithValue("@NoticeDate", resignation.NoticeDate);
            cmd.Parameters.AddWithValue("@ResignDate", resignation.ResignDate);
            cmd.Parameters.AddWithValue("@Reason", resignation.Reason);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public void DeleteResignation(int id)
        {
            SqlCommand cmd = new SqlCommand("DeleteResignation", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@ResignationId", id);

            con.Open();
            cmd.ExecuteNonQuery();
            con.Close();
        }

        public DataTable GetEmployees()
        {
            SqlDataAdapter da = new SqlDataAdapter("GetResignationEmployees", con);
            da.SelectCommand.CommandType = CommandType.StoredProcedure;

            DataTable dt = new DataTable();
            da.Fill(dt);
            return dt;
        }

        public int GetDepartmentIdByUser(int userId)
        {
            DataTable dt = GetEmployees();

            foreach (DataRow row in dt.Rows)
            {
                if (int.Parse(row["UserId"].ToString()!) == userId)
                {
                    if (row["DepartmentId"].ToString() == "")
                    {
                        return 0;
                    }
                    return int.Parse(row["DepartmentId"].ToString()!);
                }
            }
            return 0;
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

        public void SendResignationEmail(string employeeEmail, string employeeName,
            DateTime noticeDate, DateTime resignDate, string reason)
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
                mail.Subject = "Resignation Notification";

                mail.Body = "Dear " + employeeName + ",\n\n" +
                            "Your resignation has been recorded by the HR Department.\n\n" +
                            "Notice Date: " + noticeDate.ToString("dd-MM-yyyy") + "\n" +
                            "Resignation Date: " + resignDate.ToString("dd-MM-yyyy") + "\n" +
                            "Reason: " + reason + "\n\n" +
                            "Best Regards,\nHR Department";

                smtp.Credentials = new NetworkCredential(senderEmail.Trim(), senderPassword);
                smtp.EnableSsl = true;
                smtp.Send(mail);
            }
        }
    }
}