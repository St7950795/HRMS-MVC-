CREATE TABLE dbo.[__EFMigrationsHistory] (
    [MigrationId] nvarchar(150) NOT NULL,
    [ProductVersion] nvarchar(32) NOT NULL
);

CREATE TABLE dbo.[Activiti] (
    [ActivityId] int IDENTITY(1,1) NOT NULL,
    [Title] nvarchar(100) NOT NULL,
    [ActivityType] nvarchar(50) NOT NULL,
    [DueDate] datetime2(7) NOT NULL,
    [Owner] nvarchar(100) NOT NULL,
    [CreatedDate] datetime2(7) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(50) NOT NULL
);

CREATE TABLE dbo.[addAdminDocNames] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [DocName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[addEmployeeDocNames] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [DocName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[AdminDocuments] (
    [AdminDocId] int IDENTITY(1,1) NOT NULL,
    [Email] nvarchar(max) NOT NULL,
    [DocName] nvarchar(max) NOT NULL,
    [DocFile] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[AllProjects] (
    [ProjectId] int IDENTITY(1,1) NOT NULL,
    [ProjectName] nvarchar(255) NOT NULL,
    [ClientName] nvarchar(255) NOT NULL,
    [Description] nvarchar(1000) NOT NULL,
    [StartDate] datetime2(7) NOT NULL,
    [EndDate] datetime2(7) NOT NULL,
    [Priority] nvarchar(50) NOT NULL,
    [ProjectValue] float NOT NULL,
    [PriceType] nvarchar(50) NOT NULL,
    [FilePath] nvarchar(255) NOT NULL,
    [LogoPath] nvarchar(255) NOT NULL,
    [Status] nvarchar(50) NOT NULL,
    [ManagerName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Attendance] (
    [AttendanceId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [Date] datetime2(7) NOT NULL,
    [CheckIn] datetime2(7) NULL,
    [CheckOut] datetime2(7) NULL,
    [LunchIn] datetime2(7) NULL,
    [LunchOut] datetime2(7) NULL,
    [WorkingHours] decimal(18,2) NOT NULL,
    [ProductionHours] decimal(18,2) NOT NULL,
    [OvertimeHours] decimal(18,2) NOT NULL,
    [BreakHours] decimal(18,2) NOT NULL,
    [Late] int NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Categories] (
    [CategoryId] int IDENTITY(1,1) NOT NULL,
    [CategoryName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Deduction] (
    [DeductionId] int IDENTITY(1,1) NOT NULL,
    [DeductionTypeId] int NOT NULL,
    [DepartmentId] int NOT NULL,
    [DesignationId] int NOT NULL,
    [DeductionPercentage] decimal(5,2) NOT NULL,
    [CreatedAt] datetime2(7) NOT NULL,
    [CreatedBy] nvarchar(max) NULL,
    [ModifiedAt] datetime2(7) NULL,
    [ModifiedBy] nvarchar(max) NULL
);

CREATE TABLE dbo.[DeductionType] (
    [DeductionTypeId] int IDENTITY(1,1) NOT NULL,
    [DeductionsName] nvarchar(100) NOT NULL
);

CREATE TABLE dbo.[DepartmentLeaves] (
    [DepartmentLeavesId] int IDENTITY(1,1) NOT NULL,
    [DepartmentId] int NOT NULL,
    [LeaveTypeId] int NOT NULL,
    [LeavesCount] int NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Departments] (
    [DepartmentId] int IDENTITY(1,1) NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [NoOfEmployee] int NULL,
    [Status] nvarchar(max) NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[Designations] (
    [DesignationId] int IDENTITY(1,1) NOT NULL,
    [DepartmentId] int NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [NoOfEmployee] int NULL,
    [status] nvarchar(max) NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[Earning] (
    [EarningsId] int IDENTITY(1,1) NOT NULL,
    [EarntypeId] int NOT NULL,
    [EarningsPercentage] decimal(18,2) NOT NULL,
    [DepartmentId] int NOT NULL,
    [DesignationId] int NOT NULL,
    [CreatedBy] nvarchar(max) NULL,
    [CreatedAt] datetime2(7) NULL,
    [ModifiedBy] nvarchar(max) NULL,
    [ModifiedAt] datetime2(7) NULL
);

CREATE TABLE dbo.[EarningType] (
    [EarntypeId] int IDENTITY(1,1) NOT NULL,
    [EarningName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[EducationDetails] (
    [EducationDetailsId] int IDENTITY(1,1) NOT NULL,
    [EducationType] nvarchar(max) NOT NULL,
    [UniversityName] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL,
    [startdate] datetime NULL,
    [enddate] datetime NULL
);

CREATE TABLE dbo.[EmployeeBankDetails] (
    [BankDetailId] int IDENTITY(1,1) NOT NULL,
    [BankName] nvarchar(max) NOT NULL,
    [AccountNumber] nvarchar(max) NOT NULL,
    [IFSCCode] nvarchar(max) NOT NULL,
    [BranchName] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[EmployeeDeductions] (
    [EmployeeDeductionId] int IDENTITY(1,1) NOT NULL,
    [SalaryId] int NOT NULL,
    [UserId] int NOT NULL,
    [DeductionId] int NOT NULL,
    [DeductionAmount] decimal(18,2) NOT NULL
);

CREATE TABLE dbo.[EmployeeEarnings] (
    [EmployeeEarningId] int IDENTITY(1,1) NOT NULL,
    [SalaryId] int NOT NULL,
    [UserId] int NOT NULL,
    [EarningId] int NOT NULL,
    [EarningAmount] decimal(18,2) NOT NULL
);

CREATE TABLE dbo.[EmployeeFamilyDetails] (
    [FamilyDetailId] int IDENTITY(1,1) NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [Relation] nvarchar(max) NOT NULL,
    [DateOfBirth] datetime2(7) NOT NULL,
    [phone] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[EmployeePerformances] (
    [ID] int IDENTITY(1,1) NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [Department] nvarchar(max) NOT NULL,
    [EmployeeId] int NOT NULL,
    [Designation] nvarchar(max) NOT NULL,
    [DateofJoin] datetime2(7) NOT NULL,
    [ROName] nvarchar(max) NOT NULL,
    [DateofConfirmation] datetime2(7) NOT NULL,
    [RODesignation] nvarchar(max) NOT NULL,
    [Qualification] nvarchar(max) NOT NULL,
    [PreviousyearsofExp] int NOT NULL,
    [Category] nvarchar(max) NOT NULL,
    [Sub_Category] nvarchar(max) NOT NULL,
    [Weightage] int NULL,
    [Percentage_Achieved_Self] decimal(18,2) NULL,
    [Points_Scored_Self] int NOT NULL,
    [Percentage_Achieved_RO] decimal(18,2) NULL,
    [Points_Scored_RO] int NOT NULL
);

CREATE TABLE dbo.[EmployeeSalaries] (
    [SalaryId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [TotalSalary] decimal(18,2) NOT NULL,
    [NetSalary] decimal(18,2) NOT NULL,
    [CreatedDate] datetime2(7) NOT NULL,
    [UpdatedDate] datetime2(7) NULL
);

CREATE TABLE dbo.[Events] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [Title] nvarchar(max) NOT NULL,
    [Date] nvarchar(max) NOT NULL,
    [EventTypeId] int NOT NULL,
    [Status] nvarchar(max) NOT NULL CONSTRAINT [DF__Events__Status__6DCC4D03] DEFAULT (N'')
);

CREATE TABLE dbo.[EventTypes] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [Name] nvarchar(50) NOT NULL,
    [Color] nvarchar(20) NOT NULL
);

CREATE TABLE dbo.[Experience] (
    [ExperienceId] int IDENTITY(1,1) NOT NULL,
    [DesignationName] nvarchar(max) NOT NULL,
    [FromDate] datetime2(7) NOT NULL,
    [ToDate] datetime2(7) NOT NULL,
    [UserId] int NOT NULL,
    [CompanyName] varchar(100) NULL
);

CREATE TABLE dbo.[FileUploads] (
    [id] int IDENTITY(1,1) NOT NULL,
    [FileName] nvarchar(max) NOT NULL,
    [FilePath] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[GoalTrackingList] (
    [GoalTrackingId] int IDENTITY(1,1) NOT NULL,
    [Subject] nvarchar(max) NOT NULL,
    [TargetAchievement] nvarchar(max) NOT NULL,
    [StartDate] datetime2(7) NOT NULL,
    [EndDate] datetime2(7) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [GoalId] int NOT NULL
);

CREATE TABLE dbo.[GoalTypeList] (
    [GoalId] int IDENTITY(1,1) NOT NULL,
    [GoalType] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[HrmsFm_Admindocuments] (
    [DocumentId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [DocumentType] varchar(100) NOT NULL,
    [FilePath] varchar(100) NOT NULL
);

CREATE TABLE dbo.[HrmsFm_EmployeeDocuments] (
    [DocumentId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [DocumentName] varchar(200) NOT NULL,
    [FilePath] varchar(500) NOT NULL
);

CREATE TABLE dbo.[HrmsFm_Events] (
    [Eventid] int IDENTITY(1,1) NOT NULL,
    [Eventtitle] varchar(100) NOT NULL,
    [date] date NOT NULL,
    [Eventypeid] int NOT NULL,
    [status] varchar(100) NOT NULL
);

CREATE TABLE dbo.[HrmsFm_Eventtype] (
    [Eventypeid] int IDENTITY(1,1) NOT NULL,
    [Eventtypename] varchar(100) NOT NULL,
    [Eventcolor] varchar(100) NOT NULL
);

CREATE TABLE dbo.[HrmsFm_Trainer] (
    [TrainerId] int IDENTITY(1,1) NOT NULL,
    [FirstName] varchar(100) NOT NULL,
    [LastName] varchar(100) NOT NULL,
    [Email] varchar(100) NOT NULL,
    [Description] varchar(100) NOT NULL,
    [Status] varchar(100) NOT NULL,
    [Phone] varchar(100) NOT NULL,
    [Profile] varchar(100) NOT NULL
);

CREATE TABLE dbo.[HrmsFm_Training] (
    [Trainingid] int IDENTITY(1,1) NOT NULL,
    [TrainerId] int NOT NULL,
    [Trainingtypeid] int NOT NULL,
    [Roleid] int NOT NULL,
    [Trainingcost] decimal(9,2) NOT NULL,
    [Description] varchar(100) NOT NULL,
    [status] varchar(100) NOT NULL,
    [startdate] date NOT NULL,
    [enddate] date NOT NULL
);

CREATE TABLE dbo.[HrmsFm_TrainingType] (
    [Trainingtypeid] int IDENTITY(1,1) NOT NULL,
    [TrainingType] varchar(100) NOT NULL,
    [Description] varchar(100) NOT NULL,
    [status] varchar(100) NOT NULL
);

CREATE TABLE dbo.[HrmsPasswordCredentials] (
    [UserId] int NOT NULL,
    [Email] nvarchar(256) NOT NULL,
    [PasswordHash] nvarchar(512) NOT NULL
);

CREATE TABLE dbo.[KnowledgeBaseTopics] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [MasterTopic] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[LeaveBalances] (
    [LeaveBalanceId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [DepartmentLeavesId] int NOT NULL,
    [LeaveTypeId] int NOT NULL,
    [TotalLeaves] int NOT NULL,
    [UsedLeaves] int NOT NULL
);

CREATE TABLE dbo.[LeaveRequests] (
    [LeaveRequestId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [LeaveTypeId] int NOT NULL,
    [StartDate] datetime2(7) NOT NULL,
    [EndDate] datetime2(7) NOT NULL,
    [NumberOfDays] int NOT NULL,
    [Reason] nvarchar(max) NOT NULL,
    [ApprovedBy] nvarchar(max) NULL,
    [Status] nvarchar(max) NOT NULL,
    [StatusHistory] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[MasterIndicators] (
    [MasterIndicatorId] int IDENTITY(1,1) NOT NULL,
    [MasterIndicatorType] nvarchar(max) NOT NULL,
    [MasterIndicatorName] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[MasterLeaveTypes] (
    [LeaveTypeId] int IDENTITY(1,1) NOT NULL,
    [LeaveType] nvarchar(max) NOT NULL,
    [Status] nvarchar(20) NOT NULL CONSTRAINT [DF_MasterLeaveTypes_Status] DEFAULT (N'Active')
);

CREATE TABLE dbo.[Organization] (
    [OrganizationId] int IDENTITY(1,1) NOT NULL,
    [OrganizationName] nvarchar(100) NOT NULL,
    [OrganizationDescription] nvarchar(500) NOT NULL,
    [OrganizationAddress] nvarchar(max) NOT NULL,
    [OrganizationPhone] nvarchar(max) NOT NULL,
    [OrganizationEmail] nvarchar(max) NOT NULL,
    [OrganizationLogo] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Payslips] (
    [PayslipId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [Month] nvarchar(max) NOT NULL,
    [Year] int NOT NULL,
    [PayslipPath] nvarchar(max) NOT NULL,
    [GeneratedOn] datetime2(7) NOT NULL
);

CREATE TABLE dbo.[PerformanceAppriasal] (
    [PerformanceAppriasalId] int IDENTITY(1,1) NOT NULL,
    [AppraisalDate] datetime2(7) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [CustomerExperience] nvarchar(max) NOT NULL,
    [Marketing] nvarchar(max) NOT NULL,
    [Management] nvarchar(max) NOT NULL,
    [Administration] nvarchar(max) NOT NULL,
    [PresentationSkills] nvarchar(max) NOT NULL,
    [QualityofWork] nvarchar(max) NOT NULL,
    [Efficiency] nvarchar(max) NOT NULL,
    [Integrity] nvarchar(max) NOT NULL,
    [Professionalism] nvarchar(max) NOT NULL,
    [TeamWork] nvarchar(max) NOT NULL,
    [CriticalThinking] nvarchar(max) NOT NULL,
    [ConflictManagement] nvarchar(max) NOT NULL,
    [Attendance] nvarchar(max) NOT NULL,
    [AbilityToMeetDeadline] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL,
    [DepartmentId] int NULL,
    [DesignationId] int NOT NULL
);

CREATE TABLE dbo.[PerformanceIndicators] (
    [PerformanceIndicatorId] int IDENTITY(1,1) NOT NULL,
    [ApprovedBy] nvarchar(max) NOT NULL,
    [CreatedAt] datetime2(7) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [CustomerExperience] nvarchar(max) NOT NULL,
    [Marketing] nvarchar(max) NOT NULL,
    [Management] nvarchar(max) NOT NULL,
    [Administration] nvarchar(max) NOT NULL,
    [PresentationSkills] nvarchar(max) NOT NULL,
    [QualityofWork] nvarchar(max) NOT NULL,
    [Efficiency] nvarchar(max) NOT NULL,
    [Integrity] nvarchar(max) NOT NULL,
    [Professionalism] nvarchar(max) NOT NULL,
    [TeamWork] nvarchar(max) NOT NULL,
    [CriticalThinking] nvarchar(max) NOT NULL,
    [ConflictManagement] nvarchar(max) NOT NULL,
    [Attendance] nvarchar(max) NOT NULL,
    [AbilityToMeetDeadline] nvarchar(max) NOT NULL,
    [DepartmentId] int NULL,
    [DesignationId] int NOT NULL
);

CREATE TABLE dbo.[PerformanceReviews] (
    [ReviewId] int IDENTITY(1,1) NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [Department] nvarchar(max) NOT NULL,
    [EmployeeId] int NOT NULL,
    [Designation] nvarchar(max) NOT NULL,
    [DateofJoin] datetime2(7) NOT NULL,
    [ROName] nvarchar(max) NOT NULL,
    [DateofConfirmation] datetime2(7) NOT NULL,
    [RODesignation] nvarchar(max) NOT NULL,
    [Qualification] nvarchar(max) NOT NULL,
    [PreviousyearsofExp] int NOT NULL
);

CREATE TABLE dbo.[ProjectsUser] (
    [ProjectsProjectId] int NOT NULL,
    [UsersUserId] int NOT NULL
);

CREATE TABLE dbo.[Promotion] (
    [PromotionId] int IDENTITY(1,1) NOT NULL,
    [UserID] int NOT NULL,
    [DesignationFrom] nvarchar(100) NOT NULL,
    [DesignationTo] nvarchar(100) NOT NULL,
    [Date] datetime2(7) NOT NULL
);

CREATE TABLE dbo.[Resignation] (
    [ResignationId] int IDENTITY(1,1) NOT NULL,
    [UserID] int NOT NULL,
    [DepartmentId] int NOT NULL,
    [NoticeDate] datetime2(7) NOT NULL,
    [ResignDate] datetime2(7) NOT NULL,
    [Reason] nvarchar(500) NOT NULL
);

CREATE TABLE dbo.[Role] (
    [RoleId] int IDENTITY(1,1) NOT NULL,
    [RoleName] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[subTopics] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [Title] nvarchar(max) NOT NULL,
    [KnowledgeBaseTopicId] int NOT NULL
);

CREATE TABLE dbo.[Task] (
    [TaskId] int IDENTITY(1,1) NOT NULL,
    [ProjectId] int NOT NULL,
    [Title] nvarchar(255) NOT NULL,
    [Description] nvarchar(1000) NOT NULL,
    [Status] nvarchar(50) NOT NULL,
    [Priority] nvarchar(50) NOT NULL,
    [FilePath] nvarchar(255) NULL,
    [Deadline] datetime2(7) NOT NULL
);

CREATE TABLE dbo.[TaskBoards] (
    [TaskBoardId] int IDENTITY(1,1) NOT NULL,
    [ProjectId] int NOT NULL,
    [TaskId] int NOT NULL,
    [Percentage] int NOT NULL,
    [DueDate] datetime2(7) NOT NULL,
    [TasksTaskId] int NULL
);

CREATE TABLE dbo.[Taskmember] (
    [AssignedId] int IDENTITY(1,1) NOT NULL,
    [TaskId] int NOT NULL CONSTRAINT [DF__Taskmembe__TaskI__69FBBC1F] DEFAULT ((0)),
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[Termination] (
    [TerminationId] int IDENTITY(1,1) NOT NULL,
    [UserID] int NOT NULL,
    [TerminationType] nvarchar(100) NOT NULL,
    [NoticeDate] datetime2(7) NOT NULL,
    [ResignDate] datetime2(7) NOT NULL,
    [Reason] nvarchar(500) NOT NULL
);

CREATE TABLE dbo.[TicketAttachment] (
    [AttachmentId] int IDENTITY(1,1) NOT NULL,
    [TicketId] int NOT NULL,
    [FileName] nvarchar(255) NOT NULL,
    [FilePath] nvarchar(500) NOT NULL,
    [UploadedBy] int NOT NULL,
    [UploadedDate] datetime2(7) NOT NULL
);

CREATE TABLE dbo.[TicketHistory] (
    [HistoryId] int IDENTITY(1,1) NOT NULL,
    [TicketId] int NOT NULL,
    [OldStatus] nvarchar(100) NULL,
    [NewStatus] nvarchar(100) NOT NULL,
    [ChangedBy] int NOT NULL,
    [ChangedDate] datetime2(7) NOT NULL CONSTRAINT [DF__TicketHis__Chang__178D7CA5] DEFAULT (sysdatetime()),
    [Remarks] nvarchar(max) NULL
);

CREATE TABLE dbo.[TicketReplies] (
    [ReplyId] int IDENTITY(1,1) NOT NULL,
    [TicketId] int NOT NULL,
    [ReplyMessage] nvarchar(500) NOT NULL,
    [RepliedBy] nvarchar(100) NOT NULL,
    [RepliedAt] datetime2(7) NOT NULL
);

CREATE TABLE dbo.[TicketResolution] (
    [ResolutionId] int IDENTITY(1,1) NOT NULL,
    [TicketId] int NOT NULL,
    [ResolvedBy] int NOT NULL,
    [Solution] nvarchar(max) NOT NULL,
    [ResolutionNotes] nvarchar(max) NULL,
    [ResolvedDate] datetime2(7) NOT NULL
);

CREATE TABLE dbo.[Tickets] (
    [TicketId] int IDENTITY(1,1) NOT NULL,
    [TicketTitle] nvarchar(200) NOT NULL,
    [EventCategory] nvarchar(max) NOT NULL,
    [Subject] nvarchar(200) NOT NULL,
    [AssignedBy] int NULL,
    [AssignedTo] int NULL,
    [TicketDescription] nvarchar(max) NOT NULL,
    [Priority] nvarchar(50) NOT NULL,
    [Status] nvarchar(50) NOT NULL,
    [Visibility] nvarchar(10) NOT NULL,
    [CreatedAt] datetime2(7) NOT NULL,
    [TicketNo] nvarchar(30) NULL,
    [RaisedBy] int NULL,
    [AssignedDate] datetime2(7) NULL,
    [StartedDate] datetime2(7) NULL,
    [ResolvedDate] datetime2(7) NULL,
    [ClosedDate] datetime2(7) NULL
);

CREATE TABLE dbo.[Timesheets] (
    [TimesheetId] int IDENTITY(1,1) NOT NULL,
    [UserId] int NOT NULL,
    [Date] datetime2(7) NOT NULL,
    [WorkHours] decimal(12,2) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [CreatedBy] nvarchar(max) NOT NULL,
    [CreatedAt] datetime2(7) NOT NULL,
    [ApprovedBy] nvarchar(max) NULL,
    [ApprovedAt] datetime2(7) NULL,
    [ProjectId] int NOT NULL
);

CREATE TABLE dbo.[Trainer] (
    [TrainerId] int IDENTITY(1,1) NOT NULL,
    [FirstName] nvarchar(max) NOT NULL,
    [LastName] nvarchar(max) NOT NULL,
    [Role] nvarchar(max) NOT NULL,
    [Email] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [Phone] bigint NOT NULL CONSTRAINT [DF__Trainer__Phone__1DB06A4F] DEFAULT (CONVERT([bigint],(0))),
    [ProfilePicture] nvarchar(max) NULL
);

CREATE TABLE dbo.[Training] (
    [TrainingId] int IDENTITY(1,1) NOT NULL,
    [TrainerId] int NOT NULL,
    [TrainingTypeId] int NOT NULL,
    [UserId] int NOT NULL,
    [TrainingCost] decimal(18,2) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [StartDate] datetime2(7) NOT NULL,
    [EndDate] datetime2(7) NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[TrainingType] (
    [TrainingTypeId] int IDENTITY(1,1) NOT NULL,
    [TrainingTypeName] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[User] (
    [UserId] int IDENTITY(1,1) NOT NULL,
    [FirstName] nvarchar(max) NOT NULL,
    [LastName] nvarchar(max) NOT NULL,
    [Email] nvarchar(max) NOT NULL,
    [PasswordHash] nvarchar(max) NOT NULL,
    [PhoneNumber] nvarchar(max) NOT NULL,
    [RoleId] int NOT NULL,
    [DepartmentId] int NULL,
    [DesignationtId] int NULL,
    [DateOfJoining] datetime2(7) NOT NULL,
    [DateOfBirth] datetime2(7) NOT NULL,
    [Gender] nvarchar(max) NOT NULL,
    [Address] nvarchar(max) NOT NULL,
    [AboutEmployee] nvarchar(max) NOT NULL,
    [ProfilePicture] nvarchar(max) NOT NULL,
    [RoleId1] int NULL,
    [ReportingManager] nvarchar(max) NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL,
    [Status] varchar(100) NULL
);

ALTER TABLE dbo.[__EFMigrationsHistory] ADD CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId]);

ALTER TABLE dbo.[Activiti] ADD CONSTRAINT [PK_Activiti] PRIMARY KEY ([ActivityId]);

ALTER TABLE dbo.[addAdminDocNames] ADD CONSTRAINT [PK_addAdminDocNames] PRIMARY KEY ([Id]);

ALTER TABLE dbo.[addEmployeeDocNames] ADD CONSTRAINT [PK_addEmployeeDocNames] PRIMARY KEY ([Id]);

ALTER TABLE dbo.[AdminDocuments] ADD CONSTRAINT [PK_AdminDocuments] PRIMARY KEY ([AdminDocId]);

ALTER TABLE dbo.[AllProjects] ADD CONSTRAINT [PK_AllProjects] PRIMARY KEY ([ProjectId]);

ALTER TABLE dbo.[Attendance] ADD CONSTRAINT [PK_Attendance] PRIMARY KEY ([AttendanceId]);

ALTER TABLE dbo.[Categories] ADD CONSTRAINT [PK_Categories] PRIMARY KEY ([CategoryId]);

ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [PK_Deduction] PRIMARY KEY ([DeductionId]);

ALTER TABLE dbo.[DeductionType] ADD CONSTRAINT [PK_DeductionType] PRIMARY KEY ([DeductionTypeId]);

ALTER TABLE dbo.[DepartmentLeaves] ADD CONSTRAINT [PK_DepartmentLeaves] PRIMARY KEY ([DepartmentLeavesId]);

ALTER TABLE dbo.[Departments] ADD CONSTRAINT [PK_Departments] PRIMARY KEY ([DepartmentId]);

ALTER TABLE dbo.[Designations] ADD CONSTRAINT [PK_Designations] PRIMARY KEY ([DesignationId]);

ALTER TABLE dbo.[Earning] ADD CONSTRAINT [PK_Earning] PRIMARY KEY ([EarningsId]);

ALTER TABLE dbo.[EarningType] ADD CONSTRAINT [PK_EarningType] PRIMARY KEY ([EarntypeId]);

ALTER TABLE dbo.[EducationDetails] ADD CONSTRAINT [PK_EducationDetails] PRIMARY KEY ([EducationDetailsId]);

ALTER TABLE dbo.[EmployeeBankDetails] ADD CONSTRAINT [PK_EmployeeBankDetails] PRIMARY KEY ([BankDetailId]);

ALTER TABLE dbo.[EmployeeDeductions] ADD CONSTRAINT [PK_EmployeeDeductions] PRIMARY KEY ([EmployeeDeductionId]);

ALTER TABLE dbo.[EmployeeEarnings] ADD CONSTRAINT [PK_EmployeeEarnings] PRIMARY KEY ([EmployeeEarningId]);

ALTER TABLE dbo.[EmployeeFamilyDetails] ADD CONSTRAINT [PK_EmployeeFamilyDetails] PRIMARY KEY ([FamilyDetailId]);

ALTER TABLE dbo.[EmployeePerformances] ADD CONSTRAINT [PK_EmployeePerformances] PRIMARY KEY ([ID]);

ALTER TABLE dbo.[EmployeeSalaries] ADD CONSTRAINT [PK_EmployeeSalaries] PRIMARY KEY ([SalaryId]);

ALTER TABLE dbo.[Events] ADD CONSTRAINT [PK_Events] PRIMARY KEY ([Id]);

ALTER TABLE dbo.[EventTypes] ADD CONSTRAINT [PK_EventTypes] PRIMARY KEY ([Id]);

ALTER TABLE dbo.[Experience] ADD CONSTRAINT [PK_Experience] PRIMARY KEY ([ExperienceId]);

ALTER TABLE dbo.[FileUploads] ADD CONSTRAINT [PK_FileUploads] PRIMARY KEY ([id]);

ALTER TABLE dbo.[GoalTrackingList] ADD CONSTRAINT [PK_GoalTrackingList] PRIMARY KEY ([GoalTrackingId]);

ALTER TABLE dbo.[GoalTypeList] ADD CONSTRAINT [PK_GoalTypeList] PRIMARY KEY ([GoalId]);

ALTER TABLE dbo.[HrmsFm_Admindocuments] ADD CONSTRAINT [PK__HrmsFm_A__1ABEEF0FFBF6645E] PRIMARY KEY ([DocumentId]);

ALTER TABLE dbo.[HrmsFm_EmployeeDocuments] ADD CONSTRAINT [PK__HrmsFm_E__1ABEEF0FDBB270DA] PRIMARY KEY ([DocumentId]);

ALTER TABLE dbo.[HrmsFm_Events] ADD CONSTRAINT [PK__HrmsFm_E__7945F4688837D17F] PRIMARY KEY ([Eventid]);

ALTER TABLE dbo.[HrmsFm_Eventtype] ADD CONSTRAINT [PK__HrmsFm_E__49228E61F88DD297] PRIMARY KEY ([Eventypeid]);

ALTER TABLE dbo.[HrmsFm_Trainer] ADD CONSTRAINT [PK__HrmsFm_T__366A1A7C395D46AA] PRIMARY KEY ([TrainerId]);

ALTER TABLE dbo.[HrmsFm_Training] ADD CONSTRAINT [PK__HrmsFm_T__E8D6199AEF96EE79] PRIMARY KEY ([Trainingid]);

ALTER TABLE dbo.[HrmsFm_TrainingType] ADD CONSTRAINT [PK__HrmsFm_T__E104810422F4B784] PRIMARY KEY ([Trainingtypeid]);

ALTER TABLE dbo.[HrmsPasswordCredentials] ADD CONSTRAINT [PK__HrmsPass__1788CC4C6E9C9776] PRIMARY KEY ([UserId]);

ALTER TABLE dbo.[KnowledgeBaseTopics] ADD CONSTRAINT [PK_KnowledgeBaseTopics] PRIMARY KEY ([Id]);

ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [PK_LeaveBalances] PRIMARY KEY ([LeaveBalanceId]);

ALTER TABLE dbo.[LeaveRequests] ADD CONSTRAINT [PK_LeaveRequests] PRIMARY KEY ([LeaveRequestId]);

ALTER TABLE dbo.[MasterIndicators] ADD CONSTRAINT [PK_MasterIndicators] PRIMARY KEY ([MasterIndicatorId]);

ALTER TABLE dbo.[MasterLeaveTypes] ADD CONSTRAINT [PK_MasterLeaveTypes] PRIMARY KEY ([LeaveTypeId]);

ALTER TABLE dbo.[Organization] ADD CONSTRAINT [PK_Organization] PRIMARY KEY ([OrganizationId]);

ALTER TABLE dbo.[Payslips] ADD CONSTRAINT [PK_Payslips] PRIMARY KEY ([PayslipId]);

ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [PK_PerformanceAppriasal] PRIMARY KEY ([PerformanceAppriasalId]);

ALTER TABLE dbo.[PerformanceIndicators] ADD CONSTRAINT [PK_PerformanceIndicators] PRIMARY KEY ([PerformanceIndicatorId]);

ALTER TABLE dbo.[PerformanceReviews] ADD CONSTRAINT [PK_PerformanceReviews] PRIMARY KEY ([ReviewId]);

ALTER TABLE dbo.[ProjectsUser] ADD CONSTRAINT [PK_ProjectsUser] PRIMARY KEY ([ProjectsProjectId], [UsersUserId]);

ALTER TABLE dbo.[Promotion] ADD CONSTRAINT [PK_Promotion] PRIMARY KEY ([PromotionId]);

ALTER TABLE dbo.[Resignation] ADD CONSTRAINT [PK_Resignation] PRIMARY KEY ([ResignationId]);

ALTER TABLE dbo.[Role] ADD CONSTRAINT [PK_Role] PRIMARY KEY ([RoleId]);

ALTER TABLE dbo.[subTopics] ADD CONSTRAINT [PK_subTopics] PRIMARY KEY ([Id]);

ALTER TABLE dbo.[Task] ADD CONSTRAINT [PK_Task] PRIMARY KEY ([TaskId]);

ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [PK_TaskBoards] PRIMARY KEY ([TaskBoardId]);

ALTER TABLE dbo.[Taskmember] ADD CONSTRAINT [PK_Taskmember] PRIMARY KEY ([AssignedId]);

ALTER TABLE dbo.[Termination] ADD CONSTRAINT [PK_Termination] PRIMARY KEY ([TerminationId]);

ALTER TABLE dbo.[TicketAttachment] ADD CONSTRAINT [PK__TicketAt__442C64BE994719C9] PRIMARY KEY ([AttachmentId]);

ALTER TABLE dbo.[TicketHistory] ADD CONSTRAINT [PK__TicketHi__4D7B4ABD000D6EAF] PRIMARY KEY ([HistoryId]);

ALTER TABLE dbo.[TicketReplies] ADD CONSTRAINT [PK_TicketReplies] PRIMARY KEY ([ReplyId]);

ALTER TABLE dbo.[TicketResolution] ADD CONSTRAINT [PK__TicketRe__26CB8DDD4B7E9399] PRIMARY KEY ([ResolutionId]);

ALTER TABLE dbo.[Tickets] ADD CONSTRAINT [PK_Tickets] PRIMARY KEY ([TicketId]);

ALTER TABLE dbo.[Timesheets] ADD CONSTRAINT [PK_Timesheets] PRIMARY KEY ([TimesheetId]);

ALTER TABLE dbo.[Trainer] ADD CONSTRAINT [PK_Trainer] PRIMARY KEY ([TrainerId]);

ALTER TABLE dbo.[Training] ADD CONSTRAINT [PK_Training] PRIMARY KEY ([TrainingId]);

ALTER TABLE dbo.[TrainingType] ADD CONSTRAINT [PK_TrainingType] PRIMARY KEY ([TrainingTypeId]);

ALTER TABLE dbo.[User] ADD CONSTRAINT [PK_User] PRIMARY KEY ([UserId]);

CREATE NONCLUSTERED INDEX [IX_Attendance_UserId] ON dbo.[Attendance] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_Deduction_DeductionTypeId] ON dbo.[Deduction] ([DeductionTypeId]);

CREATE NONCLUSTERED INDEX [IX_Deduction_DepartmentId] ON dbo.[Deduction] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_Deduction_DesignationId] ON dbo.[Deduction] ([DesignationId]);

CREATE NONCLUSTERED INDEX [IX_DepartmentLeaves_DepartmentId] ON dbo.[DepartmentLeaves] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_DepartmentLeaves_LeaveTypeId] ON dbo.[DepartmentLeaves] ([LeaveTypeId]);

CREATE NONCLUSTERED INDEX [IX_Designations_DepartmentId] ON dbo.[Designations] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_Earning_DepartmentId] ON dbo.[Earning] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_Earning_DesignationId] ON dbo.[Earning] ([DesignationId]);

CREATE NONCLUSTERED INDEX [IX_Earning_EarntypeId] ON dbo.[Earning] ([EarntypeId]);

CREATE NONCLUSTERED INDEX [IX_EducationDetails_UserId] ON dbo.[EducationDetails] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeBankDetails_UserId] ON dbo.[EmployeeBankDetails] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeDeductions_DeductionId] ON dbo.[EmployeeDeductions] ([DeductionId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeDeductions_SalaryId] ON dbo.[EmployeeDeductions] ([SalaryId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeEarnings_EarningId] ON dbo.[EmployeeEarnings] ([EarningId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeEarnings_SalaryId] ON dbo.[EmployeeEarnings] ([SalaryId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeFamilyDetails_UserId] ON dbo.[EmployeeFamilyDetails] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_EmployeeSalaries_UserId] ON dbo.[EmployeeSalaries] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_Experience_UserId] ON dbo.[Experience] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_FileUploads_UserId] ON dbo.[FileUploads] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_GoalTrackingList_GoalId] ON dbo.[GoalTrackingList] ([GoalId]);

CREATE NONCLUSTERED INDEX [IX_LeaveBalances_DepartmentLeavesId] ON dbo.[LeaveBalances] ([DepartmentLeavesId]);

CREATE NONCLUSTERED INDEX [IX_LeaveBalances_LeaveTypeId] ON dbo.[LeaveBalances] ([LeaveTypeId]);

CREATE NONCLUSTERED INDEX [IX_LeaveBalances_UserId] ON dbo.[LeaveBalances] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_LeaveRequests_LeaveTypeId] ON dbo.[LeaveRequests] ([LeaveTypeId]);

CREATE NONCLUSTERED INDEX [IX_LeaveRequests_UserId] ON dbo.[LeaveRequests] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_Payslips_UserId] ON dbo.[Payslips] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_PerformanceAppriasal_DepartmentId] ON dbo.[PerformanceAppriasal] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_PerformanceAppriasal_DesignationId] ON dbo.[PerformanceAppriasal] ([DesignationId]);

CREATE NONCLUSTERED INDEX [IX_PerformanceAppriasal_UserId] ON dbo.[PerformanceAppriasal] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_PerformanceIndicators_DepartmentId] ON dbo.[PerformanceIndicators] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_PerformanceIndicators_DesignationId] ON dbo.[PerformanceIndicators] ([DesignationId]);

CREATE NONCLUSTERED INDEX [IX_ProjectsUser_UsersUserId] ON dbo.[ProjectsUser] ([UsersUserId]);

CREATE NONCLUSTERED INDEX [IX_Promotion_UserID] ON dbo.[Promotion] ([UserID]);

CREATE NONCLUSTERED INDEX [IX_Resignation_DepartmentId] ON dbo.[Resignation] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_Resignation_UserID] ON dbo.[Resignation] ([UserID]);

CREATE NONCLUSTERED INDEX [IX_subTopics_KnowledgeBaseTopicId] ON dbo.[subTopics] ([KnowledgeBaseTopicId]);

CREATE NONCLUSTERED INDEX [IX_Task_ProjectId] ON dbo.[Task] ([ProjectId]);

CREATE NONCLUSTERED INDEX [IX_TaskBoards_ProjectId] ON dbo.[TaskBoards] ([ProjectId]);

CREATE NONCLUSTERED INDEX [IX_TaskBoards_TaskId] ON dbo.[TaskBoards] ([TaskId]);

CREATE NONCLUSTERED INDEX [IX_TaskBoards_TasksTaskId] ON dbo.[TaskBoards] ([TasksTaskId]);

CREATE NONCLUSTERED INDEX [IX_Taskmember_TaskId] ON dbo.[Taskmember] ([TaskId]);

CREATE NONCLUSTERED INDEX [IX_Taskmember_UserId] ON dbo.[Taskmember] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_Termination_UserID] ON dbo.[Termination] ([UserID]);

CREATE NONCLUSTERED INDEX [IX_TicketReplies_TicketId] ON dbo.[TicketReplies] ([TicketId]);

CREATE NONCLUSTERED INDEX [IX_Tickets_AssignedBy] ON dbo.[Tickets] ([AssignedBy]);

CREATE NONCLUSTERED INDEX [IX_Tickets_AssignedTo] ON dbo.[Tickets] ([AssignedTo]);

CREATE NONCLUSTERED INDEX [IX_Timesheets_ProjectId] ON dbo.[Timesheets] ([ProjectId]);

CREATE NONCLUSTERED INDEX [IX_Timesheets_UserId] ON dbo.[Timesheets] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_Training_TrainerId] ON dbo.[Training] ([TrainerId]);

CREATE NONCLUSTERED INDEX [IX_Training_TrainingTypeId] ON dbo.[Training] ([TrainingTypeId]);

CREATE NONCLUSTERED INDEX [IX_Training_UserId] ON dbo.[Training] ([UserId]);

CREATE NONCLUSTERED INDEX [IX_User_DepartmentId] ON dbo.[User] ([DepartmentId]);

CREATE NONCLUSTERED INDEX [IX_User_DesignationtId] ON dbo.[User] ([DesignationtId]);

CREATE NONCLUSTERED INDEX [IX_User_RoleId] ON dbo.[User] ([RoleId]);

CREATE NONCLUSTERED INDEX [IX_User_RoleId1] ON dbo.[User] ([RoleId1]);

ALTER TABLE dbo.[HrmsFm_Admindocuments] ADD CONSTRAINT [FK__HrmsFm_Ad__UserI__753864A1] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[HrmsFm_EmployeeDocuments] ADD CONSTRAINT [FK__HrmsFm_Em__UserI__7814D14C] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[HrmsFm_Events] ADD CONSTRAINT [FK__HrmsFm_Ev__Event__69C6B1F5] FOREIGN KEY ([Eventypeid]) REFERENCES dbo.[HrmsFm_Eventtype] ([Eventypeid]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[HrmsFm_Training] ADD CONSTRAINT [FK__HrmsFm_Tr__Rolei__725BF7F6] FOREIGN KEY ([Roleid]) REFERENCES dbo.[Role] ([RoleId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[HrmsFm_Training] ADD CONSTRAINT [FK__HrmsFm_Tr__Train__7073AF84] FOREIGN KEY ([TrainerId]) REFERENCES dbo.[HrmsFm_Trainer] ([TrainerId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[HrmsFm_Training] ADD CONSTRAINT [FK__HrmsFm_Tr__Train__7167D3BD] FOREIGN KEY ([Trainingtypeid]) REFERENCES dbo.[HrmsFm_TrainingType] ([Trainingtypeid]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[HrmsPasswordCredentials] ADD CONSTRAINT [FK__HrmsPassw__UserI__269AB60B] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[TicketAttachment] ADD CONSTRAINT [FK__TicketAtt__Ticke__1D4655FB] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[TicketHistory] ADD CONSTRAINT [FK__TicketHis__Ticke__1699586C] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[TicketResolution] ADD CONSTRAINT [FK__TicketRes__Ticke__1A69E950] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[Attendance] ADD CONSTRAINT [FK_Attendance_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [FK_Deduction_DeductionType_DeductionTypeId] FOREIGN KEY ([DeductionTypeId]) REFERENCES dbo.[DeductionType] ([DeductionTypeId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [FK_Deduction_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [FK_Deduction_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[DepartmentLeaves] ADD CONSTRAINT [FK_DepartmentLeaves_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[DepartmentLeaves] ADD CONSTRAINT [FK_DepartmentLeaves_MasterLeaveTypes_LeaveTypeId] FOREIGN KEY ([LeaveTypeId]) REFERENCES dbo.[MasterLeaveTypes] ([LeaveTypeId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[Designations] ADD CONSTRAINT [FK_Designations_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[Earning] ADD CONSTRAINT [FK_Earning_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Earning] ADD CONSTRAINT [FK_Earning_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Earning] ADD CONSTRAINT [FK_Earning_EarningType_EarntypeId] FOREIGN KEY ([EarntypeId]) REFERENCES dbo.[EarningType] ([EarntypeId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EducationDetails] ADD CONSTRAINT [FK_EducationDetails_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeBankDetails] ADD CONSTRAINT [FK_EmployeeBankDetails_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeDeductions] ADD CONSTRAINT [FK_EmployeeDeductions_Deduction_DeductionId] FOREIGN KEY ([DeductionId]) REFERENCES dbo.[Deduction] ([DeductionId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeDeductions] ADD CONSTRAINT [FK_EmployeeDeductions_EmployeeSalaries_SalaryId] FOREIGN KEY ([SalaryId]) REFERENCES dbo.[EmployeeSalaries] ([SalaryId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeEarnings] ADD CONSTRAINT [FK_EmployeeEarnings_Earning_EarningId] FOREIGN KEY ([EarningId]) REFERENCES dbo.[Earning] ([EarningsId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeEarnings] ADD CONSTRAINT [FK_EmployeeEarnings_EmployeeSalaries_SalaryId] FOREIGN KEY ([SalaryId]) REFERENCES dbo.[EmployeeSalaries] ([SalaryId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeFamilyDetails] ADD CONSTRAINT [FK_EmployeeFamilyDetails_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[EmployeeSalaries] ADD CONSTRAINT [FK_EmployeeSalaries_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Experience] ADD CONSTRAINT [FK_Experience_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[FileUploads] ADD CONSTRAINT [FK_FileUploads_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[GoalTrackingList] ADD CONSTRAINT [FK_GoalTrackingList_GoalTypeList_GoalId] FOREIGN KEY ([GoalId]) REFERENCES dbo.[GoalTypeList] ([GoalId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [FK_LeaveBalances_DepartmentLeaves_DepartmentLeavesId] FOREIGN KEY ([DepartmentLeavesId]) REFERENCES dbo.[DepartmentLeaves] ([DepartmentLeavesId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [FK_LeaveBalances_MasterLeaveTypes_LeaveTypeId] FOREIGN KEY ([LeaveTypeId]) REFERENCES dbo.[MasterLeaveTypes] ([LeaveTypeId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [FK_LeaveBalances_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[LeaveRequests] ADD CONSTRAINT [FK_LeaveRequests_MasterLeaveTypes_LeaveTypeId] FOREIGN KEY ([LeaveTypeId]) REFERENCES dbo.[MasterLeaveTypes] ([LeaveTypeId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[LeaveRequests] ADD CONSTRAINT [FK_LeaveRequests_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Payslips] ADD CONSTRAINT [FK_Payslips_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [FK_PerformanceAppriasal_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [FK_PerformanceAppriasal_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [FK_PerformanceAppriasal_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[PerformanceIndicators] ADD CONSTRAINT [FK_PerformanceIndicators_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[PerformanceIndicators] ADD CONSTRAINT [FK_PerformanceIndicators_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[ProjectsUser] ADD CONSTRAINT [FK_ProjectsUser_AllProjects_ProjectsProjectId] FOREIGN KEY ([ProjectsProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[ProjectsUser] ADD CONSTRAINT [FK_ProjectsUser_User_UsersUserId] FOREIGN KEY ([UsersUserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Promotion] ADD CONSTRAINT [FK_Promotion_User_UserID] FOREIGN KEY ([UserID]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Resignation] ADD CONSTRAINT [FK_Resignation_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Resignation] ADD CONSTRAINT [FK_Resignation_User_UserID] FOREIGN KEY ([UserID]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[subTopics] ADD CONSTRAINT [FK_subTopics_KnowledgeBaseTopics_KnowledgeBaseTopicId] FOREIGN KEY ([KnowledgeBaseTopicId]) REFERENCES dbo.[KnowledgeBaseTopics] ([Id]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Task] ADD CONSTRAINT [FK_Task_AllProjects_ProjectId] FOREIGN KEY ([ProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [FK_TaskBoards_AllProjects_ProjectId] FOREIGN KEY ([ProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [FK_TaskBoards_Task_TaskId] FOREIGN KEY ([TaskId]) REFERENCES dbo.[Task] ([TaskId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [FK_TaskBoards_Task_TasksTaskId] FOREIGN KEY ([TasksTaskId]) REFERENCES dbo.[Task] ([TaskId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[Taskmember] ADD CONSTRAINT [FK_Taskmember_Task_TaskId] FOREIGN KEY ([TaskId]) REFERENCES dbo.[Task] ([TaskId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Taskmember] ADD CONSTRAINT [FK_Taskmember_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Termination] ADD CONSTRAINT [FK_Termination_User_UserID] FOREIGN KEY ([UserID]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[TicketReplies] ADD CONSTRAINT [FK_TicketReplies_Tickets_TicketId] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Tickets] ADD CONSTRAINT [FK_Tickets_User_AssignedBy] FOREIGN KEY ([AssignedBy]) REFERENCES dbo.[User] ([UserId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[Tickets] ADD CONSTRAINT [FK_Tickets_User_AssignedTo] FOREIGN KEY ([AssignedTo]) REFERENCES dbo.[User] ([UserId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[Timesheets] ADD CONSTRAINT [FK_Timesheets_AllProjects_ProjectId] FOREIGN KEY ([ProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Timesheets] ADD CONSTRAINT [FK_Timesheets_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Training] ADD CONSTRAINT [FK_Training_Trainer_TrainerId] FOREIGN KEY ([TrainerId]) REFERENCES dbo.[Trainer] ([TrainerId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Training] ADD CONSTRAINT [FK_Training_TrainingType_TrainingTypeId] FOREIGN KEY ([TrainingTypeId]) REFERENCES dbo.[TrainingType] ([TrainingTypeId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[Training] ADD CONSTRAINT [FK_Training_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Designations_DesignationtId] FOREIGN KEY ([DesignationtId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Role_RoleId] FOREIGN KEY ([RoleId]) REFERENCES dbo.[Role] ([RoleId]) ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Role_RoleId1] FOREIGN KEY ([RoleId1]) REFERENCES dbo.[Role] ([RoleId]) ON DELETE NO ACTION ON UPDATE NO ACTION;
