using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.VisualBasic;
using System.Security.Claims;

namespace HRMS_MVC__main_.Controllers
{
    public class MasterDocumentController : Controller
    {
        private readonly IMasterDocument service;

        public MasterDocumentController(IMasterDocument service)
        {
            this.service = service;
        }
        public IActionResult Index()
        {
            return View("admindoc");
        }

        public IActionResult admindocname(MasterDocument m)
        {
            string msg = service.addAdminDocName(m);
            TempData["Message"] = msg;
            return RedirectToAction("Index");
        }

        [HttpGet]
        public IActionResult admindoclist()
        {
            var docs = service.GetAdminDocuments();
            return View(docs);
        }

        [HttpGet]
        public IActionResult empdoc()
        {
            return View();
        }


        [HttpPost]
        public IActionResult empdoc(MasterDocument m)
        {
            string msg = service.addEmpDocName(m);
            TempData["Message"] = msg;
            return RedirectToAction("empdoc");
        }

        public IActionResult empdoclist()
        {
            var docs = service.GetEmpDocuments();
            return View(docs);
        }

        [HttpGet]
        public IActionResult Deleteadmindoc(MasterDocument a)
        {
            service.Deleteadmindoc(a);
            return View("admindoclist");
        }

       
        public IActionResult Deleteempdoc(MasterDocument e)
        {
            service.Deleteempdoc(e);
            return RedirectToAction("empdoclist");
        }

        [HttpGet]

        public IActionResult AdminFileUpload()
        {
            ViewBag.Users = service.GetUsers();
            ViewBag.Documents = service.GetAdminDocuments();

            AdminFileUploadViewModel model = new AdminFileUploadViewModel()
            {
                Documents = new List<Adminfileupload>()
        {
            new Adminfileupload()
        }
            };
            return View(model);
        }


        [HttpGet]

        public IActionResult EmpFileUpload()
        {
            ViewBag.Users = service.GetUsers();
            ViewBag.Documents = service.GetEmpDocuments();

            AdminFileUploadViewModel model = new AdminFileUploadViewModel()
            {
                Documents = new List<Adminfileupload>()
        {
            new Adminfileupload()
        }
            };
            return View(model);
        } 
        public IActionResult SaveAdminFile(AdminFileUploadViewModel model)
        {
            foreach (var doc in model.Documents)
            {
                string folder = "wwwroot/AdminDocuments/";

                if (!Directory.Exists(folder))
                {
                    Directory.CreateDirectory(folder);
                }

                string fileName = doc.File.FileName;
                string path = folder + fileName;

                FileStream fs = new FileStream(path, FileMode.Create);
                doc.File.CopyTo(fs);
                fs.Close();

                string docName = "";

                foreach (var d in service.GetAdminDocuments())
                {
                    if (d.Id == doc.DocId)
                    {
                        docName = d.DocName;
                    }
                }

                Adminfileupload upload = new Adminfileupload()
                {
                    UserId = model.UserId,
                    FileName = docName,
                    FilePath = "/AdminDocuments/" + fileName
                };

                service.SaveFileUpload(upload);
            }

            TempData["Message"] = "Documents uploaded successfully";

            return RedirectToAction("AdminFileUpload");

        }


        public IActionResult SaveEmpFile(AdminFileUploadViewModel model)
        {
            foreach (var doc in model.Documents)
            {
                string folder = "wwwroot/AdminDocuments/";

                if (!Directory.Exists(folder))
                {
                    Directory.CreateDirectory(folder);
                }

                string fileName = doc.File.FileName;
                string path = folder + fileName;

                FileStream fs = new FileStream(path, FileMode.Create);
                doc.File.CopyTo(fs);
                fs.Close();

                string docName = "";

                foreach (var d in service.GetEmpDocuments())
                {
                    if (d.Id == doc.DocId)
                    {
                        docName = d.DocName;
                    }
                }

                Adminfileupload upload = new Adminfileupload()
                {
                    UserId = model.UserId,
                    FileName = docName,
                    FilePath = "/AdminDocuments/" + fileName
                };

                service.SaveFileUpload(upload);
            }

            TempData["Message"] = "Documents uploaded successfully";

            return RedirectToAction("AdminFileUpload");

        }

        [Authorize]
        public IActionResult EmployeeFileList()
        {
            int UserId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));

            var files = service.GetEmployeeFiles(UserId);

            return View(files);
        }

        public IActionResult AdminFileList()
        {
            var files = service.GetAllAdminFiles();
            return View(files);
        }

        [HttpPost]
        public IActionResult DeleteAdminFile(int Id)
        {
             service.DeleteAdminFile(Id);

            return RedirectToAction("AdminFileList");
        }


        [HttpPost]
        public IActionResult DeleteEmpFile(int Id)
        {
            service.DeleteEmpFile(Id);

            return RedirectToAction("EmployeeFileList");
        }
    }
}
