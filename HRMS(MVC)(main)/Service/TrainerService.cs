using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;
using System.Data;
using System.Data.Common;

namespace HRMS_MVC__main_.Service
{
    public class TrainerService : ITrainer
    {

        SqlConnection conn;

        public TrainerService(IConfiguration configuration)
        {
            string cnf = configuration.GetConnectionString("Hrms");
            conn = new SqlConnection(cnf);
            conn.Open();

        }

        public string addtrainer(Trainer t)
        {
            string q = $"execute sp_AddTrainer '{t.FirstName}','{t.LastName}','{t.Role}','{t.Email}','{t.Description}','{t.Status}','{t.Phone}','{t.ProfilePicture}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }

        public List<Role> GetRole()
        {
            List<Role> role = new List<Role>();
            string q = "execute sp_FetchRole";

            SqlCommand cmd = new SqlCommand(q, conn);

            SqlDataReader rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                int id = int.Parse(rdr["RoleId"].ToString());
                string rname = rdr["RoleName"].ToString();

                var r = new Role()
                {
                    RoleId = id,
                    RoleName = rname
                };

                role.Add(r);
            }
            rdr.Close();
            return role;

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

        public void EditTrainer(Trainer t)
        {
            string q = $"execute sp_updateTrainer '{t.TrainerId}', '{t.FirstName}', '{t.LastName}', '{t.Role}', '{t.Email}', '{t.Description}', '{t.Status}', '{t.Phone}', '{t.ProfilePicture}'";

            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();


        }

        public void DeleteTrainer(Trainer t)
        {
            string q = $"execute sp_Deletetrainer '{t.TrainerId}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        
    }
}
