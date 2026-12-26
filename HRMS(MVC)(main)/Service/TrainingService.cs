using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Service
{
    public class TrainingService : ITraining
    {
        SqlConnection conn;
        public TrainingService(IConfiguration configuration)
        {
            string cnf = configuration.GetConnectionString("Hrms");
            conn = new SqlConnection(cnf);
            conn.Open();
        }

        public void addTraining(Training tr)
        {
            string q = $"execute sp_AddTraining '{tr.TrainerId}','{tr.TrainingTypeId}','{tr.UserId}','{tr.TrainingCost}','{tr.Description}','{tr.Status}','{tr.StartDate}','{tr.EndDate}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        public List<Trainer> GetTrainers()
        {
            List<Trainer> trainer = new List<Trainer>();

            string q = "execute sp_FetchTrainer";

            SqlCommand cmd = new SqlCommand(q, conn);
            SqlDataReader dr = cmd.ExecuteReader();

            while (dr.Read())
            {
                int id = int.Parse(dr["Trainerid"].ToString());
                string fname = dr["FirstName"].ToString();
                string lname = dr["LastName"].ToString();
                string role = dr["Role"].ToString();

                string email = dr["Email"].ToString();
                string description = dr["description"].ToString();
                string status = dr["status"].ToString();
                string phone = dr["phone"].ToString();
                string image = dr["ProfilePicture"].ToString();


                var t = new Trainer()
                {
                    TrainerId = id,
                    FirstName = fname,
                    LastName = lname,
                    Role = role,
                    Email = email,
                    Description = description,
                    Status = status,
                    Phone = phone,
                    ProfilePicture = image
                };

                trainer.Add(t);
            }
            dr.Close();
            return trainer;
        }

        public List<TrainingType> getTrainingType()
        {
            List<TrainingType> type = new List<TrainingType>();
            string q = "execute sp_fetchTrainingType";
            SqlCommand cmd = new SqlCommand(q, conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["TrainingTypeId"].ToString());
                string typename = rdr["TrainingTypeName"].ToString();
                string des = rdr["Description"].ToString();
                string status = rdr["Status"].ToString();

                var tt = new TrainingType()
                {
                    TrainingTypeId = id,
                    TrainingTypeName = typename,
                    Description = des,
                    Status = status
                };

                type.Add(tt);
            }
            rdr.Close();
            return type;
        }

        public List<Training> GetTraining()
        {
            List<Training> tr = new List<Training>();

            string q = "execute sp_fetchTraining";
            SqlCommand cmd = new SqlCommand(q, conn);

            

            SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                int trid = Convert.ToInt32(rdr["TrainingId"]);

                string fname = rdr["TrainerName"].ToString();
                string ttname = rdr["TrainingTypeName"].ToString();
                string emp = rdr["EmployeeName"].ToString();
                decimal trcost = decimal.Parse(rdr["TrainingCost"].ToString());
                string des = rdr["Description"].ToString();
                string status = rdr["Status"].ToString();
                string sdate = rdr["StartDate"].ToString();
                string Edate = rdr["EndDate"].ToString();

                var trr = new Training()
                {
                    TrainingId = trid,
                    TrainerName = fname,
                    TrainingTypeName = ttname,
                    EmployeeName = emp,
                    TrainingCost = trcost,
                    Description = des,
                    Status = status,
                    StartDate = sdate,
                    EndDate = Edate
                };

                tr.Add(trr);
            }

            rdr.Close();
          

            return tr;
        }

        public List<User> GetUser()
        {
            List<User> u = new List<User>();
            string q = "execute sp_fetchuser";
            SqlCommand cmd = new SqlCommand(q,conn);
            SqlDataReader r = cmd.ExecuteReader();
            while (r.Read())
            {
                int id = int.Parse(r["UserId"].ToString());
                string name = r["FirstName"].ToString();

                var uu = new User()
                {

                    UserId = id,
                    FirstName = name

                    
                };
                
                u.Add(uu);
               
            }
            r.Close();
            return u;

        }

        public void EditTraining(Training tr)
        {
            string q = $"execute sp_EditTraining '{tr.TrainingId}','{tr.TrainerId}','{tr.TrainingTypeId}','{tr.UserId}','{tr.TrainingCost}','{tr.Description}','{tr.Status}','{tr.StartDate}','{tr.EndDate}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        public void DeleteTraining(Training tr)
        {
            string q = $"execute sp_DeleteTraining '{tr.TrainingId}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
        }
    }
}
