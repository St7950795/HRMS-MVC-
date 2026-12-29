using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.Data.SqlClient;
using System.Globalization;
using static System.Net.WebRequestMethods;

namespace HRMS_MVC__main_.Service
{
    public class MasterDocumentService : IMasterDocument
    {
        SqlConnection conn;

        public MasterDocumentService(IConfiguration configuration)
        {
            string cnf = configuration.GetConnectionString("Hrms");
            conn = new SqlConnection(cnf);
            conn.Open();
        }
        public string addAdminDocName(MasterDocument m)
        {
            string q =$"execute sp_addadmindocname '{m.DocName}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }

        public string addEmpDocName(MasterDocument m)
        {
            string q = $"execute sp_addempdocname '{m.DocName}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }

        public List<MasterDocument> GetAdminDocuments()
        {
            List<MasterDocument> admin = new List<MasterDocument>();
            string q = "execute sp_fetchadmindocname";
            SqlCommand cmd = new SqlCommand(q,conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["Id"].ToString());
                string name = rdr["DocName"].ToString();

                var a = new MasterDocument()
                { 
                    Id=id,
                 DocName=name
                };

                admin.Add(a);
            }
            rdr.Close();
            return admin;
        }

        public List<MasterDocument> GetEmpDocuments()
        {
            List<MasterDocument> emp = new List<MasterDocument>();
            string q = "execute sp_fetchempdocname";
            SqlCommand cmd = new SqlCommand(q,conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["Id"].ToString());
                string name = rdr["DocName"].ToString();

                var e = new MasterDocument()
                {
                    Id = id,
                    DocName = name
                };

                emp.Add(e);

            }
            rdr.Close();
            return emp;
        }

        public void Deleteadmindoc(MasterDocument a)
        {
            string q = $"execute deleteadmindoc '{a.Id}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        public void Deleteempdoc(MasterDocument e)
        {
            string q = $"execute deleteempdoc '{e.Id}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
        }

        public List<User> GetUsers()
        {
            List<User> u = new List<User>();
            string q = "execute sp_fetchuser";
            SqlCommand cmd = new SqlCommand(q, conn);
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

        public string SaveFileUpload(Adminfileupload m)
        {
            string q = $"execute sp_savefileupload '{m.FileName}','{m.FilePath}','{m.UserId}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }

        public string SaveEmpFileUpload(Adminfileupload m)
        {
            string q = $"execute sp_savefileupload '{m.FileName}','{m.FilePath}','{m.UserId}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            string msg = cmd.ExecuteScalar().ToString();
            return msg;
        }


        public List<Adminfileupload> GetEmployeeFiles(int UserId)
        {
            List<Adminfileupload> files = new List<Adminfileupload>();
            string q = $"execute sp_fetchEmployeefiles '{UserId}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["id"].ToString());
                string fname = rdr["FileName"].ToString();
                string fpath = rdr["FilePath"].ToString();
                int uid = int.Parse(rdr["UserId"].ToString());

                var f = new Adminfileupload() 
                {
                 Id=id,
                 FileName=fname,
                 FilePath=fpath,
                 UserId=uid
                };
                files.Add(f);

            }
            return files;
        }

        public List<Adminfileupload> GetAllAdminFiles()
        {
            List<Adminfileupload> f = new List<Adminfileupload>();
            string q = "execute sp_fetchadmindoclist";
            SqlCommand cmd = new SqlCommand(q, conn);
            SqlDataReader rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                int id = int.Parse(rdr["id"].ToString());
                string fname = rdr["FileName"].ToString();
                string fpath = rdr["FilePath"].ToString();
                int uid = int.Parse(rdr["UserId"].ToString());
                string uname = rdr["FirstName"].ToString();

                var a = new Adminfileupload()
                {
                    Id = id,
                    FileName = fname,
                    FilePath = fpath,
                    UserId = uid,
                    FirstName=uname
                    
                };
                f.Add(a);
            }
            rdr.Close();
            return f;
        }

        public void DeleteAdminFile(int Id)
        {
            String q =$"execute sp_deleteadminfile '{Id}'";
            SqlCommand cmd = new SqlCommand(q,conn);
            cmd.ExecuteNonQuery();
        }

        public void DeleteEmpFile(int Id)
        {
            String q = $"execute sp_deleteEmpfile '{Id}'";
            SqlCommand cmd = new SqlCommand(q, conn);
            cmd.ExecuteNonQuery();
        }
    }
}
