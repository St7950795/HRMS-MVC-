using HRMS_MVC__main_.Models;

namespace HRMS_MVC__main_.Interface
{
    public interface IMasterDocument
    {
        string addAdminDocName(MasterDocument m);
        List<MasterDocument> GetAdminDocuments();
        void Deleteadmindoc(MasterDocument a);
        string addEmpDocName(MasterDocument m);
        List<MasterDocument> GetEmpDocuments();
        void Deleteempdoc(MasterDocument e);

        List<User> GetUsers();

        string SaveFileUpload(Adminfileupload m);
        string SaveEmpFileUpload(Adminfileupload m);

        List<Adminfileupload> GetEmployeeFiles(int UserId);

        List<Adminfileupload> GetAllAdminFiles();

        void DeleteAdminFile(int Id);
        void DeleteEmpFile(int Id);
    }
}
