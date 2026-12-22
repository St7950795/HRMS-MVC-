-- Sanitized development snapshot. Shared credentials are for local development only.
SET IDENTITY_INSERT dbo.[Role] ON;
INSERT dbo.[Role] ([RoleId],[RoleName],[Status]) VALUES
(3,N'Admin',N'Active'),
(8,N'Manager',N'Active'),
(10,N'Employee',N'Active'),
(11,N'Test1',N'Active'),
(12,N'Test2',N'Inactive');
SET IDENTITY_INSERT dbo.[Role] OFF;
GO
SET IDENTITY_INSERT dbo.[Departments] ON;
INSERT dbo.[Departments] ([DepartmentId],[Name],[NoOfEmployee],[Status]) VALUES
(25,N'IT',NULL,N'Active'),
(26,N'HR',NULL,N'Inactive'),
(27,N'Test1',NULL,N'Active'),
(28,N'Test2',NULL,N'Active'),
(29,N'Test3',NULL,N'Inactive');
SET IDENTITY_INSERT dbo.[Departments] OFF;
GO
SET IDENTITY_INSERT dbo.[Designations] ON;
INSERT dbo.[Designations] ([DesignationId],[DepartmentId],[Name],[NoOfEmployee],[status]) VALUES
(12,25,N'Software Developer',NULL,N'Active'),
(15,25,N'Sales',NULL,N'Active'),
(16,27,N'Test1',NULL,N'Inactive'),
(18,25,N'Intern',0,N'Active');
SET IDENTITY_INSERT dbo.[Designations] OFF;
GO
SET IDENTITY_INSERT dbo.[User] ON;
INSERT dbo.[User] ([UserId],[FirstName],[LastName],[Email],[PasswordHash],[PhoneNumber],[RoleId],[DepartmentId],[DesignationtId],[DateOfJoining],[DateOfBirth],[Gender],[Address],[AboutEmployee],[ProfilePicture],[RoleId1],[ReportingManager],[Status]) VALUES
(1,N'Admin',N'Demo 1',N'admin@example.invalid',N'disabled',N'',3,NULL,12,N'2024-02-01',N'1990-01-01',N'',N'',N'',N'',NULL,NULL,N'Active'),
(2,N'Manager',N'Demo 2',N'manager@example.invalid',N'disabled',N'',8,25,12,N'2024-12-01',N'1990-01-01',N'',N'',N'',N'',NULL,NULL,N'Active'),
(5,N'Employee',N'Demo 5',N'employee5@example.invalid',N'disabled',N'',10,25,12,N'2024-01-01',N'1990-01-01',N'',N'',N'',N'',NULL,N'Manager',N'Active'),
(6,N'Employee',N'Demo 6',N'employee6@example.invalid',N'disabled',N'',10,25,15,N'2024-02-01',N'1990-01-01',N'',N'',N'',N'',NULL,N'Manager',N'Active'),
(3,N'Employee',N'Demo 3',N'employee@example.invalid',N'disabled',N'',10,25,12,N'2024-03-01',N'1990-01-01',N'',N'',N'',N'',NULL,N'Manager',N'Active'),
(7,N'Employee',N'Demo 7',N'employee7@example.invalid',N'disabled',N'',10,25,12,N'2024-05-01',N'1990-01-01',N'',N'',N'',N'',NULL,N'Manager',N'Active'),
(4,N'Employee',N'Demo 4',N'employee4@example.invalid',N'disabled',N'',10,25,12,N'2024-07-01',N'1990-01-01',N'',N'',N'',N'',NULL,N'Manager',N'Active');
SET IDENTITY_INSERT dbo.[User] OFF;
GO
SET IDENTITY_INSERT dbo.[AllProjects] ON;
INSERT dbo.[AllProjects] ([ProjectId],[ProjectName],[ClientName],[Description],[StartDate],[EndDate],[Priority],[ProjectValue],[PriceType],[FilePath],[LogoPath],[Status],[ManagerName]) VALUES
(15,N'Project 15',N'Client 5',N'',N'2025-02-26T00:00:00',N'2025-02-20T00:00:00',N'High',0,N'$',N'',N'',N'Active',N'Manager'),
(16,N'Project 16',N'Client 2',N'',N'2025-02-06T00:00:00',N'2025-02-27T00:00:00',N'Medium',0,N'$',N'',N'',N'Active',N'Manager'),
(18,N'Project 18',N'Client 6',N'',N'2025-03-07T00:00:00',N'2025-03-13T00:00:00',N'High',0,N'$',N'',N'',N'Inactive',N'Manager'),
(19,N'Project 19',N'Client 3',N'',N'2025-03-06T00:00:00',N'2025-03-20T00:00:00',N'High',0,N'INR',N'',N'',N'Active',N'Manager'),
(24,N'Project 24',N'Client 1',N'',N'2026-12-08T00:00:00',N'2026-12-09T00:00:00',N'Medium',0,N'',N'',N'',N'Active',N'Manager'),
(25,N'Project 25',N'Client 4',N'',N'2026-12-16T00:00:00',N'2027-01-02T00:00:00',N'Medium',0,N'',N'',N'',N'Active',N'Manager'),
(26,N'Project 26',N'Client 3',N'',N'2026-12-18T00:00:00',N'2027-01-09T00:00:00',N'Medium',0,N'',N'',N'',N'Active',N'Manager');
SET IDENTITY_INSERT dbo.[AllProjects] OFF;
GO
INSERT dbo.[ProjectsUser] ([ProjectsProjectId],[UsersUserId]) VALUES
(15,5),
(15,6),
(15,7),
(16,2),
(16,3),
(18,7),
(18,4),
(19,3),
(19,7),
(19,4);
GO
SET IDENTITY_INSERT dbo.[Task] ON;
INSERT dbo.[Task] ([TaskId],[ProjectId],[Title],[Description],[Status],[Priority],[Deadline]) VALUES
(18,15,N'Task 18',N'',N'Inprogress',N'Medium',N'2025-02-28T00:00:00'),
(19,16,N'Task 19',N'',N'Completed',N'High',N'2025-02-25T00:00:00'),
(20,15,N'Task 20',N'',N'Pending',N'High',N'2025-02-20T00:00:00'),
(22,16,N'Task 22',N'',N'Pending',N'High',N'2025-02-20T00:00:00'),
(23,15,N'Task 23',N'',N'Inprogress',N'High',N'2025-02-13T00:00:00'),
(24,16,N'Task 24',N'',N'Onhold',N'Medium',N'2025-02-15T00:00:00'),
(25,16,N'Task 25',N'',N'Pending',N'Low',N'2025-02-14T00:00:00'),
(26,18,N'Task 26',N'',N'Onhold',N'High',N'2025-03-12T00:00:00'),
(27,18,N'Task 27',N'',N'Onhold',N'Medium',N'2025-03-05T00:00:00');
SET IDENTITY_INSERT dbo.[Task] OFF;
GO
SET IDENTITY_INSERT dbo.[TaskBoards] ON;
INSERT dbo.[TaskBoards] ([TaskBoardId],[ProjectId],[TaskId],[Percentage],[DueDate],[TasksTaskId]) VALUES
(1,15,18,20,N'2025-02-19T00:00:00',NULL),
(2,15,19,30,N'2025-02-27T00:00:00',NULL),
(3,15,23,75,N'2025-02-17T00:00:00',NULL),
(4,16,19,80,N'2025-02-14T00:00:00',NULL),
(5,18,26,20,N'2025-03-18T00:00:00',NULL),
(6,18,27,30,N'2025-03-12T00:00:00',NULL);
SET IDENTITY_INSERT dbo.[TaskBoards] OFF;
GO
SET IDENTITY_INSERT dbo.[Taskmember] ON;
INSERT dbo.[Taskmember] ([AssignedId],[TaskId],[UserId]) VALUES
(1,18,6),
(2,18,7),
(3,19,3),
(4,20,6),
(5,22,3),
(6,23,6),
(7,24,3),
(8,25,2),
(9,26,4),
(10,27,4);
SET IDENTITY_INSERT dbo.[Taskmember] OFF;
GO
SET IDENTITY_INSERT dbo.[MasterLeaveTypes] ON;
INSERT dbo.[MasterLeaveTypes] ([LeaveTypeId],[LeaveType],[Status]) VALUES
(4,N'Paid Leave',N'Active'),
(5,N'Sick Leave',N'Active');
SET IDENTITY_INSERT dbo.[MasterLeaveTypes] OFF;
GO
SET IDENTITY_INSERT dbo.[DepartmentLeaves] ON;
INSERT dbo.[DepartmentLeaves] ([DepartmentLeavesId],[DepartmentId],[LeaveTypeId],[LeavesCount],[Status]) VALUES
(7,25,4,5,N'Active'),
(8,25,5,4,N'Active');
SET IDENTITY_INSERT dbo.[DepartmentLeaves] OFF;
GO
SET IDENTITY_INSERT dbo.[LeaveBalances] ON;
INSERT dbo.[LeaveBalances] ([LeaveBalanceId],[UserId],[DepartmentLeavesId],[LeaveTypeId],[TotalLeaves],[UsedLeaves]) VALUES
(35,2,7,4,5,0),
(36,5,7,4,5,0),
(37,6,7,4,5,3),
(38,3,7,4,5,0),
(39,7,7,4,5,0),
(40,4,7,4,5,2),
(41,2,8,5,4,0),
(42,5,8,5,4,0),
(43,6,8,5,4,1),
(44,3,8,5,4,0),
(45,7,8,5,4,0),
(46,4,8,5,4,0);
SET IDENTITY_INSERT dbo.[LeaveBalances] OFF;
GO
SET IDENTITY_INSERT dbo.[LeaveRequests] ON;
INSERT dbo.[LeaveRequests] ([LeaveRequestId],[UserId],[LeaveTypeId],[StartDate],[EndDate],[NumberOfDays],[Reason],[ApprovedBy],[Status],[StatusHistory]) VALUES
(11,6,4,N'2025-04-10T00:00:00',N'2025-04-12T00:00:00',3,N'Demo request',N'Manager',N'Rejected',N'[]'),
(12,6,4,N'2025-04-10T00:00:00',N'2025-04-12T00:00:00',2,N'Demo request',N'Manager',N'Approved',N'[]'),
(13,6,4,N'2025-04-11T00:00:00',N'2025-04-12T00:00:00',2,N'Demo request',N'Manager',N'Rejected',N'[]'),
(14,6,4,N'2025-03-25T00:00:00',N'2025-03-27T00:00:00',3,N'Demo request',N'Manager',N'Rejected',N'[]'),
(15,6,4,N'2025-03-25T00:00:00',N'2025-03-27T00:00:00',2,N'Demo request',N'Manager',N'Rejected',N'[]'),
(16,6,4,N'2025-03-25T00:00:00',N'2025-03-27T00:00:00',2,N'Demo request',N'Manager',N'Rejected',N'[]'),
(17,6,4,N'2025-04-10T00:00:00',N'2025-04-12T00:00:00',3,N'Demo request',N'Manager',N'Rejected',N'[]'),
(18,6,4,N'2025-03-25T00:00:00',N'2025-03-27T00:00:00',2,N'Demo request',N'Manager',N'Pending',N'[]'),
(19,4,4,N'2025-04-10T00:00:00',N'2025-04-12T00:00:00',2,N'Demo request',N'Manager',N'Approved',N'[]'),
(20,4,4,N'2025-04-07T00:00:00',N'2025-04-08T00:00:00',2,N'Demo request',N'Manager',N'Rejected',N'[]'),
(21,6,4,N'2027-01-13T00:00:00',N'2027-01-13T00:00:00',1,N'Demo request',N'Manager',N'Approved',N'[]'),
(22,6,5,N'2027-01-14T00:00:00',N'2027-01-14T00:00:00',1,N'Demo request',N'Manager',N'Approved',N'[]');
SET IDENTITY_INSERT dbo.[LeaveRequests] OFF;
GO
SET IDENTITY_INSERT dbo.[Attendance] ON;
INSERT dbo.[Attendance] ([AttendanceId],[UserId],[Date],[CheckIn],[CheckOut],[WorkingHours],[ProductionHours],[OvertimeHours],[BreakHours],[Late],[Status]) VALUES
(28,6,N'2025-03-29T00:00:00',NULL,NULL,0,0,0,0,0,N'Absent'),
(29,4,N'2025-03-30T00:00:00',N'2025-03-30T09:00:00',N'2025-03-30T17:00:00',8,8,0,0,0,N'Present'),
(30,6,N'2027-01-06T00:00:00',NULL,NULL,0,0,0,0,0,N'Absent'),
(31,6,N'2027-01-07T00:00:00',NULL,NULL,0,0,0,0,0,N'Absent'),
(32,2,N'2027-01-07T00:00:00',NULL,NULL,0,0,0,0,0,N'Absent'),
(33,6,N'2027-01-10T00:00:00',NULL,NULL,0,0,0,0,0,N'Absent'),
(36,6,N'2027-01-11T00:00:00',NULL,NULL,0,0,0,0,0,N'Absent'),
(39,6,N'2027-01-12T00:00:00',N'2027-01-12T09:00:00',N'2027-01-12T17:00:00',8,8,0,0,0,N'Present'),
(42,6,N'2027-01-13T00:00:00',N'2027-01-13T09:00:00',N'2027-01-13T17:00:00',8,8,0,0,0,N'Present');
SET IDENTITY_INSERT dbo.[Attendance] OFF;
GO
SET IDENTITY_INSERT dbo.[Timesheets] ON;
INSERT dbo.[Timesheets] ([TimesheetId],[UserId],[Date],[WorkHours],[Status],[CreatedBy],[CreatedAt],[ApprovedBy],[ApprovedAt],[ProjectId]) VALUES
(12,6,N'2025-03-28T00:00:00',8,N'Rejected',N'Demo',N'2025-03-28T00:00:00',N'Manager',N'2025-03-29T16:19:19.7864641',15),
(13,6,N'2025-03-14T00:00:00',8,N'Rejected',N'Demo',N'2025-03-14T00:00:00',N'Manager',N'2025-03-29T16:19:19.8106212',16),
(14,6,N'2025-03-29T00:00:00',8,N'Approved',N'Demo',N'2025-03-29T00:00:00',N'Manager',N'2025-03-29T16:19:49.0240914',15),
(15,4,N'2025-03-29T00:00:00',8,N'Rejected',N'Demo',N'2025-03-29T00:00:00',N'Manager',N'2027-01-12T11:40:49.1066667',18),
(16,4,N'2025-04-02T00:00:00',8,N'Approved',N'Demo',N'2025-04-02T00:00:00',N'Manager',N'2025-04-01T10:27:45.8596843',16),
(17,4,N'2025-04-03T00:00:00',8,N'Approved',N'Demo',N'2025-04-03T00:00:00',N'Manager',N'2025-04-01T10:27:45.8689426',16),
(20,6,N'2027-01-12T00:00:00',8,N'Rejected',N'Demo',N'2027-01-12T00:00:00',N'Manager',N'2027-01-12T12:08:07.6000000',19),
(21,6,N'2027-01-13T00:00:00',8,N'Approved',N'Demo',N'2027-01-13T00:00:00',NULL,NULL,15);
SET IDENTITY_INSERT dbo.[Timesheets] OFF;
GO
SET IDENTITY_INSERT dbo.[EventTypes] ON;
INSERT dbo.[EventTypes] ([Id],[Name],[Color]) VALUES
(5,N'Holiday',N'#563d7c');
SET IDENTITY_INSERT dbo.[EventTypes] OFF;
GO
SET IDENTITY_INSERT dbo.[Events] ON;
INSERT dbo.[Events] ([Id],[Title],[Date],[EventTypeId],[Status]) VALUES
(5,N'Holiday 5',N'2025-02-26',5,N'Active'),
(7,N'Holiday 7',N'2025-03-14',5,N'Active'),
(8,N'Holiday 8',N'2025-03-26',5,N'Active');
SET IDENTITY_INSERT dbo.[Events] OFF;
GO
SET IDENTITY_INSERT dbo.[Activiti] ON;
INSERT dbo.[Activiti] ([ActivityId],[Title],[ActivityType],[DueDate],[Owner],[CreatedDate],[Description],[Status]) VALUES
(1,N'Activity 1',N'Meeting',N'2025-02-05T00:00:00',N'Manager',N'0001-01-01T00:00:00',N'',N'ongoing');
SET IDENTITY_INSERT dbo.[Activiti] OFF;
GO
SET IDENTITY_INSERT dbo.[Organization] ON;
INSERT dbo.[Organization] ([OrganizationId],[OrganizationName],[OrganizationDescription],[OrganizationAddress],[OrganizationPhone],[OrganizationEmail],[OrganizationLogo]) VALUES
(4,N'Demo Organization',N'',N'',N'',N'admin@example.invalid',N'');
SET IDENTITY_INSERT dbo.[Organization] OFF;
GO
SET IDENTITY_INSERT dbo.[GoalTypeList] ON;
INSERT dbo.[GoalTypeList] ([GoalId],[GoalType],[Description],[Status]) VALUES
(6,N'Team goal',N'',N'Active');
SET IDENTITY_INSERT dbo.[GoalTypeList] OFF;
GO
SET IDENTITY_INSERT dbo.[GoalTrackingList] ON;
INSERT dbo.[GoalTrackingList] ([GoalTrackingId],[Subject],[TargetAchievement],[StartDate],[EndDate],[Description],[Status],[GoalId]) VALUES
(5,N'Team milestone',N'100',N'2025-02-07T00:00:00',N'2025-02-27T00:00:00',N'',N'Active',6);
SET IDENTITY_INSERT dbo.[GoalTrackingList] OFF;
GO
SET IDENTITY_INSERT dbo.[TrainingType] ON;
INSERT dbo.[TrainingType] ([TrainingTypeId],[TrainingTypeName],[Description],[Status]) VALUES
(4,N'Course 4',N'',N'Active'),
(5,N'Course 5',N'',N'Active'),
(6,N'Course 6',N'',N'Inactive'),
(9,N'Course 9',N'',N'Active');
SET IDENTITY_INSERT dbo.[TrainingType] OFF;
GO
SET IDENTITY_INSERT dbo.[Trainer] ON;
INSERT dbo.[Trainer] ([TrainerId],[FirstName],[LastName],[Role],[Email],[Description],[Status],[Phone]) VALUES
(4,N'Trainer',N'Demo 4',N'Trainer',N'trainer4@example.invalid',N'',N'Active',0),
(7,N'Trainer',N'Demo 7',N'Trainer',N'trainer7@example.invalid',N'',N'Active',0);
SET IDENTITY_INSERT dbo.[Trainer] OFF;
GO
SET IDENTITY_INSERT dbo.[Training] ON;
INSERT dbo.[Training] ([TrainingId],[TrainerId],[TrainingTypeId],[UserId],[TrainingCost],[Description],[Status],[StartDate],[EndDate]) VALUES
(9,4,4,6,0,N'',N'Active',N'2025-02-15T00:00:00',N'2025-02-22T00:00:00'),
(10,7,9,4,0,N'',N'Active',N'2025-03-07T00:00:00',N'2025-03-28T00:00:00');
SET IDENTITY_INSERT dbo.[Training] OFF;
GO
SET IDENTITY_INSERT dbo.[Tickets] ON;
INSERT dbo.[Tickets] ([TicketId],[TicketTitle],[EventCategory],[Subject],[AssignedBy],[AssignedTo],[TicketDescription],[Priority],[Status],[Visibility],[CreatedAt],[TicketNo],[RaisedBy],[AssignedDate],[StartedDate],[ResolvedDate],[ClosedDate]) VALUES
(3,N'Ticket 3',N'Support',N'Demo issue',1,2,N'',N'Medium',N'In Progress',N'Public',N'2025-02-17T16:21:51.3030506',N'T-3',NULL,NULL,NULL,NULL,NULL),
(7,N'Ticket 7',N'Support',N'Demo issue',NULL,NULL,N'',N'High',N'Open',N'Public',N'2026-12-14T21:46:14.4143634',N'T-7',5,NULL,NULL,NULL,NULL),
(8,N'Ticket 8',N'Support',N'Demo issue',2,4,N'',N'Medium',N'Resolved',N'Public',N'2026-12-15T11:01:35.1491060',N'T-8',7,N'2026-12-15T11:03:04.7426851',N'2026-12-15T11:06:28.1027705',N'2026-12-15T11:06:59.4528145',NULL);
SET IDENTITY_INSERT dbo.[Tickets] OFF;
GO
SET IDENTITY_INSERT dbo.[TicketHistory] ON;
INSERT dbo.[TicketHistory] ([HistoryId],[TicketId],[OldStatus],[NewStatus],[ChangedBy],[ChangedDate]) VALUES
(1,7,NULL,N'Open',5,N'2026-12-14T21:46:14.4405484'),
(8,8,NULL,N'Open',7,N'2026-12-15T11:01:35.1555025'),
(9,8,N'Open',N'Assigned',2,N'2026-12-15T11:03:04.7443038'),
(10,8,N'Assigned',N'In Progress',4,N'2026-12-15T11:06:28.1057774'),
(11,8,N'In Progress',N'Resolved',4,N'2026-12-15T11:06:59.4538192');
SET IDENTITY_INSERT dbo.[TicketHistory] OFF;
GO
SET IDENTITY_INSERT dbo.[TicketReplies] ON;
INSERT dbo.[TicketReplies] ([ReplyId],[TicketId],[ReplyMessage],[RepliedBy],[RepliedAt]) VALUES
(1,3,N'Demo reply',N'Support',N'2025-02-19T10:14:04.9555985'),
(3,8,N'Demo reply',N'Support',N'2026-12-15T11:03:04.7448596');
SET IDENTITY_INSERT dbo.[TicketReplies] OFF;
GO
SET IDENTITY_INSERT dbo.[TicketResolution] ON;
INSERT dbo.[TicketResolution] ([ResolutionId],[TicketId],[ResolvedBy],[Solution],[ResolvedDate]) VALUES
(3,8,4,N'Demo resolution',N'2026-12-15T11:06:59.4518220');
SET IDENTITY_INSERT dbo.[TicketResolution] OFF;
GO
SET IDENTITY_INSERT dbo.[KnowledgeBaseTopics] ON;
INSERT dbo.[KnowledgeBaseTopics] ([Id],[MasterTopic]) VALUES
(1,N'Topic 1'),
(2,N'Topic 2'),
(3,N'Topic 3'),
(4,N'Topic 4');
SET IDENTITY_INSERT dbo.[KnowledgeBaseTopics] OFF;
GO
SET IDENTITY_INSERT dbo.[subTopics] ON;
INSERT dbo.[subTopics] ([Id],[Title],[KnowledgeBaseTopicId]) VALUES
(1,N'Article 1',1),
(2,N'Article 2',1),
(3,N'Article 3',1),
(4,N'Article 4',1),
(5,N'Article 5',1),
(6,N'Article 6',1),
(7,N'Article 7',2),
(8,N'Article 8',2),
(9,N'Article 9',3),
(10,N'Article 10',3),
(11,N'Article 11',3),
(12,N'Article 12',4),
(13,N'Article 13',4),
(14,N'Article 14',4),
(15,N'Article 15',4),
(16,N'Article 16',4);
SET IDENTITY_INSERT dbo.[subTopics] OFF;
GO
SET IDENTITY_INSERT dbo.[Categories] ON;
INSERT dbo.[Categories] ([CategoryId],[CategoryName]) VALUES
(3,N'General');
SET IDENTITY_INSERT dbo.[Categories] OFF;
GO

-- Synthetic fixtures for private records. File references intentionally have no payload.
INSERT dbo.addAdminDocNames (DocName) VALUES ('Handbook'),('Policy');
INSERT dbo.AdminDocuments (Email,DocName,DocFile) VALUES ('admin@example.invalid','Handbook','');
INSERT dbo.HrmsFm_Admindocuments (UserId,DocumentType,FilePath) VALUES (1,'Policy','');
INSERT dbo.HrmsFm_EmployeeDocuments (UserId,DocumentName,FilePath) VALUES (3,'Demo document','');
INSERT dbo.FileUploads (FileName,FilePath,UserId)
SELECT CONCAT('Demo file ',UserId),'',UserId FROM dbo.[User] WHERE UserId BETWEEN 3 AND 6;
INSERT dbo.EducationDetails (EducationType,UniversityName,UserId) VALUES ('Degree','Demo University',3);
INSERT dbo.Experience (DesignationName,FromDate,ToDate,UserId,CompanyName)
VALUES ('Intern','20230101','20231231',3,'Demo Company');
INSERT dbo.EmployeeBankDetails (BankName,AccountNumber,IFSCCode,BranchName,UserId)
VALUES ('Demo Bank','0000000000','DEMO0000000','Demo Branch',3);
INSERT dbo.EmployeeFamilyDetails (Name,Relation,DateOfBirth,phone,UserId)
VALUES ('Demo Relative','Sibling','19920101','',3);
GO
INSERT dbo.HrmsFm_Eventtype (Eventtypename,Eventcolor) VALUES ('Holiday','#563d7c');
INSERT dbo.HrmsFm_Events (Eventtitle,[date],Eventypeid,status) VALUES ('Demo holiday','20261225',1,'Active');
INSERT dbo.HrmsFm_Trainer (FirstName,LastName,Email,Description,Status,Phone,Profile)
VALUES ('Demo','Trainer','course@example.invalid','','Active','','');
INSERT dbo.HrmsFm_TrainingType (TrainingType,Description,status) VALUES ('Orientation','','Active');
INSERT dbo.HrmsFm_Training (TrainerId,Trainingtypeid,Roleid,Trainingcost,Description,status,startdate,enddate)
VALUES (1,1,10,0,'Orientation','Active','20260101','20260102');
GO
INSERT dbo.DeductionType (DeductionsName) VALUES ('Demo deduction');
INSERT dbo.Deduction (DeductionTypeId,DepartmentId,DesignationId,DeductionPercentage,CreatedAt)
VALUES (1,25,12,5,'20260101');
INSERT dbo.EarningType (EarningName) VALUES ('Allowance'),('Bonus'),('Travel'),('Housing'),('Meals'),('Overtime'),('Commission'),('Incentive'),('Other');
INSERT dbo.Earning (EarntypeId,EarningsPercentage,DepartmentId,DesignationId) VALUES (1,10,25,12);
INSERT dbo.EmployeeSalaries (UserId,TotalSalary,NetSalary,CreatedDate)
SELECT UserId,20000,21000,'20260101' FROM dbo.[User] WHERE UserId IN (3,5,6);
INSERT dbo.EmployeeDeductions (SalaryId,UserId,DeductionId,DeductionAmount)
SELECT SalaryId,UserId,1,1000 FROM dbo.EmployeeSalaries;
INSERT dbo.EmployeeEarnings (SalaryId,UserId,EarningId,EarningAmount)
SELECT SalaryId,UserId,1,2000 FROM dbo.EmployeeSalaries;
INSERT dbo.Payslips (UserId,[Month],[Year],PayslipPath,GeneratedOn)
SELECT UserId,'January',2026,'','20260201' FROM dbo.[User];
GO
INSERT dbo.PerformanceIndicators (ApprovedBy,CreatedAt,Status,CustomerExperience,Marketing,Management,Administration,PresentationSkills,QualityofWork,Efficiency,Integrity,Professionalism,TeamWork,CriticalThinking,ConflictManagement,Attendance,AbilityToMeetDeadline,DepartmentId,DesignationId)
SELECT 'Manager','20260101','Active','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good',DepartmentId,DesignationId
FROM dbo.Designations WHERE DesignationId IN (12,15);
INSERT dbo.PerformanceAppriasal (AppraisalDate,Status,CustomerExperience,Marketing,Management,Administration,PresentationSkills,QualityofWork,Efficiency,Integrity,Professionalism,TeamWork,CriticalThinking,ConflictManagement,Attendance,AbilityToMeetDeadline,UserId,DepartmentId,DesignationId)
SELECT '20260101','Active','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good','Good',UserId,DepartmentId,DesignationtId
FROM dbo.[User] WHERE UserId IN (3,5,6);

;WITH Numbers AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM Numbers WHERE n<39)
INSERT dbo.EmployeePerformances (Name,Department,EmployeeId,Designation,DateofJoin,ROName,DateofConfirmation,
    RODesignation,Qualification,PreviousyearsofExp,Category,Sub_Category,Weightage,Percentage_Achieved_Self,
    Points_Scored_Self,Percentage_Achieved_RO,Points_Scored_RO)
SELECT CONCAT(u.FirstName,' ',u.LastName),d.Name,u.UserId,g.Name,u.DateOfJoining,'Manager',
    DATEADD(month,3,u.DateOfJoining),'Manager','Degree',1,'Skills',CONCAT('Skill ',n),10,80,8,80,8
FROM Numbers JOIN dbo.[User] u ON u.UserId=3+(n-1)%5
JOIN dbo.Departments d ON d.DepartmentId=u.DepartmentId
JOIN dbo.Designations g ON g.DesignationId=u.DesignationtId;

DECLARE @items TABLE (n int);
INSERT @items VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10);
INSERT dbo.Promotion (UserID,DesignationFrom,DesignationTo,[Date])
SELECT 3+(n-1)%5,'Intern','Software Developer',DATEADD(month,n,'20250101') FROM @items;
INSERT dbo.Resignation (UserID,DepartmentId,NoticeDate,ResignDate,Reason)
SELECT 3+(n-1)%5,25,DATEADD(month,n,'20260101'),DATEADD(month,n,'20260201'),'Demo record' FROM @items WHERE n<=6;
INSERT dbo.Termination (UserID,TerminationType,NoticeDate,ResignDate,Reason)
SELECT 3+(n-1)%5,'End of contract',DATEADD(month,n,'20260101'),DATEADD(month,n,'20260201'),'Demo record' FROM @items WHERE n<=8;
GO
INSERT dbo.__EFMigrationsHistory (MigrationId,ProductVersion) VALUES
('20250130171516_employyee','7.0.0'),
('20250201062511_training','7.0.0'),
('20250201063016_trainings','7.0.0'),
('20250201083737_finaldbpulse360','7.0.0'),
('20250201164635_task','7.0.0'),
('20250201191513_employeemodel','7.0.0'),
('20250201220629_Payslips','7.0.0'),
('20250202081135_earning','7.0.0'),
('20250202082634_earning2','7.0.0'),
('20250202090251_earningfk','7.0.0'),
('20250202114652_payslipdeduction','7.0.0'),
('20250202122512_payslipdearning','7.0.0'),
('20250203074906_Employee','7.0.0'),
('20250204170727_Payslip','7.0.0'),
('20250205075751_chat','7.0.0'),
('20250205212616_Projecttask','7.0.0'),
('20250205215207_aaplicationdbTaskboards','7.0.0'),
('20250206114351_eventstatus','7.0.0'),
('20250207082704_event','7.0.0'),
('20250207121601_final1','7.0.0');
GO

INSERT dbo.HrmsPasswordCredentials (UserId, Email, PasswordHash)
SELECT u.UserId,u.Email,a.PasswordHash FROM dbo.[User] u JOIN (VALUES
    ('admin@example.invalid',@admin),
    ('manager@example.invalid',@manager),
    ('employee@example.invalid',@employee),
    ('employee4@example.invalid',@employee4),
    ('employee5@example.invalid',@employee5),
    ('employee6@example.invalid',@employee6),
    ('employee7@example.invalid',@employee7)
) a(Email,PasswordHash) ON u.Email=a.Email;
IF @@ROWCOUNT <> 7 THROW 51000, 'Expected seven development accounts.', 1;
