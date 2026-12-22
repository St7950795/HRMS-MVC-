-- Synthetic records for a newly created local database only.
INSERT dbo.Organization (OrganizationName, OrganizationDescription, OrganizationAddress, OrganizationPhone, OrganizationEmail, OrganizationLogo)
VALUES ('HRMS Local', 'Development workspace', 'Demo Office', '0000000000', 'admin@example.test', '');
INSERT dbo.[Role] (RoleName, Status, CreatedAt)
VALUES ('Admin','Active',GETDATE()), ('Manager','Active',GETDATE()), ('Employee','Active',GETDATE());
INSERT dbo.Departments (Name, NoOfEmployee, Status, CreatedAt) VALUES ('Engineering',3,'Active',GETDATE());
INSERT dbo.Designations (DepartmentId, Name, NoOfEmployee, Status, CreatedAt)
VALUES (1,'Administrator',1,'Active',GETDATE()), (1,'Team Lead',1,'Active',GETDATE()),
       (1,'Developer',1,'Active',GETDATE()), (1,'Senior Developer',0,'Active',GETDATE());

-- Password authentication uses HrmsPasswordCredentials, populated by the installer.
INSERT dbo.[User] (FirstName, LastName, Email, PasswordHash, PhoneNumber, RoleId, DepartmentId,
    DesignationtId, DateOfJoining, DateOfBirth, Gender, Address, AboutEmployee, ProfilePicture, Status, CreatedAt, ReportingManager)
SELECT 'Local', RoleName, LOWER(RoleName)+'@example.test', '', '0000000000', RoleId, 1,
    RoleId, DATEADD(month,-2,GETDATE()), '19950101', 'Other', 'Demo Office', 'Development account', '', 'Active', GETDATE(),
    CASE WHEN RoleName='Employee' THEN 'Local Manager' END
FROM dbo.[Role] r ORDER BY r.RoleId;

INSERT dbo.MasterLeaveTypes (LeaveType,Status) VALUES ('Annual Leave','Active'),('Sick Leave','Active');
INSERT dbo.DepartmentLeaves (DepartmentId,LeaveTypeId,LeavesCount,Status)
SELECT 1,LeaveTypeId,12,'Active' FROM dbo.MasterLeaveTypes;
INSERT dbo.LeaveBalances (UserId,DepartmentLeavesId,LeaveTypeId,TotalLeaves,UsedLeaves)
SELECT u.UserId,d.DepartmentLeavesId,d.LeaveTypeId,d.LeavesCount,0 FROM dbo.[User] u CROSS JOIN dbo.DepartmentLeaves d;
INSERT dbo.EarningType (EarningName) VALUES ('Basic Salary'),('House Rent Allowance');
INSERT dbo.DeductionType (DeductionsName) VALUES ('Provident Fund'),('Professional Tax');
INSERT dbo.EmployeeSalaries (UserId,TotalSalary,NetSalary,CreatedDate) VALUES (3,50000,50000,GETDATE());

INSERT dbo.AllProjects (ProjectName,ClientName,Description,StartDate,EndDate,Priority,ProjectValue,PriceType,FilePath,LogoPath,Status,ManagerName)
VALUES ('Employee onboarding','Demo Office','Prepare a new hire checklist',GETDATE(),DATEADD(day,30,GETDATE()),'High',10000,'Fixed','','','Active','Local Manager');
INSERT dbo.ProjectsUser (ProjectsProjectId,UsersUserId) VALUES (1,2),(1,3);
INSERT dbo.Task (ProjectId,Title,Description,Status,Priority,Deadline)
VALUES (1,'Review checklist','Confirm onboarding steps','Pending','High',DATEADD(day,7,GETDATE()));
INSERT dbo.Taskmember (TaskId,UserId) VALUES (1,3);
INSERT dbo.TaskBoards (ProjectId,TaskId,Percentage,DueDate) VALUES (1,1,0,DATEADD(day,7,GETDATE()));
INSERT dbo.Categories (CategoryName) VALUES ('General'),('IT Support');
INSERT dbo.HrmsFm_Eventtype (Eventtypename,Eventcolor) VALUES ('Team meeting','#3366cc');
INSERT dbo.HrmsFm_Events (Eventtitle,[date],Eventypeid,status) VALUES ('Team welcome',DATEADD(day,1,GETDATE()),1,'Active');
INSERT dbo.HrmsFm_Trainer (FirstName,LastName,Email,Description,Status,Phone,Profile)
VALUES ('Local','Trainer','trainer@example.test','Onboarding','Active','0000000000','');
INSERT dbo.HrmsFm_TrainingType (TrainingType,Description,status) VALUES ('Orientation','New hire orientation','Active');
INSERT dbo.HrmsFm_Training (TrainerId,Trainingtypeid,Roleid,Trainingcost,Description,status,startdate,enddate)
VALUES (1,1,3,0,'New hire orientation','Active',DATEADD(day,2,GETDATE()),DATEADD(day,3,GETDATE()));
