using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;

namespace HRMS_MVC__main_.Service
{
    public class TrainingTypeService : ITrainingType
    {
        SqlConnection conn;
        public TrainingTypeService(IConfiguration configuration)
        {
            string cnf = configuration.GetConnectionString("Hrms");
            conn = new SqlConnection(cnf);
            conn.Open();
        }
        public string addTrainingType(TrainingType t)
        {
            string q = $"execute sp_addTrainingtype '{t.TrainingTypeId}','{t.TrainingTypeName}','{t.Description}','{t.Status}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }


        public List<TrainingType> getTrainingType()
        {
            List<TrainingType> type = new List<TrainingType>();
            string q = "execute sp_fetchTrainingType";
            SqlCommand cmd = new SqlCommand(q,conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["TrainingTypeId"].ToString());
                string typename = rdr["TrainingTypeName"].ToString();
                string des = rdr["Description"].ToString();
                string status = rdr["Status"].ToString();

                var tt = new TrainingType()
                { 
                 TrainingTypeId=id,
                 TrainingTypeName=typename,
                 Description=des,
                 Status=status
                };

                type.Add(tt);                
            }
            return type;
        }


        public void DeleteTrainingType(TrainingType tt)
        {
            string q = $"execute sp_DeleteTrainingType '{tt.TrainingTypeId}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        public void EditTrainingType(TrainingType tt)
        {
            string q = $"execute sp_editTrainingType '{tt.TrainingTypeId}','{tt.TrainingTypeName}','{tt.Description}','{tt.Status}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }
    }
}
