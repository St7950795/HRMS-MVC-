-- Empty HRMS development schema. Run only in a new database.
CREATE TABLE dbo.[Activiti] (
    [ActivityId] int IDENTITY NOT NULL,
    [Title] nvarchar(100) NOT NULL,
    [ActivityType] nvarchar(50) NOT NULL,
    [DueDate] datetime2 NOT NULL,
    [Owner] nvarchar(100) NOT NULL,
    [CreatedDate] datetime2 NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(50) NOT NULL
);

CREATE TABLE dbo.[addAdminDocNames] (
    [Id] int IDENTITY NOT NULL,
    [DocName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[addEmployeeDocNames] (
    [Id] int IDENTITY NOT NULL,
    [DocName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[AdminDocuments] (
    [AdminDocId] int IDENTITY NOT NULL,
    [Email] nvarchar(max) NOT NULL,
    [DocName] nvarchar(max) NOT NULL,
    [DocFile] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[AllProjects] (
    [ProjectId] int IDENTITY NOT NULL,
    [ProjectName] nvarchar(255) NOT NULL,
    [ClientName] nvarchar(255) NOT NULL,
    [Description] nvarchar(1000) NOT NULL,
    [StartDate] datetime2 NOT NULL,
    [EndDate] datetime2 NOT NULL,
    [Priority] nvarchar(50) NOT NULL,
    [ProjectValue] float NOT NULL,
    [PriceType] nvarchar(50) NOT NULL,
    [FilePath] nvarchar(255) NOT NULL,
    [LogoPath] nvarchar(255) NOT NULL,
    [Status] nvarchar(50) NOT NULL,
    [ManagerName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Attendance] (
    [AttendanceId] int IDENTITY NOT NULL,
    [UserId] int NOT NULL,
    [Date] datetime2 NOT NULL,
    [CheckIn] datetime2 NULL,
    [CheckOut] datetime2 NULL,
    [LunchIn] datetime2 NULL,
    [LunchOut] datetime2 NULL,
    [WorkingHours] decimal(18,2) NOT NULL,
    [ProductionHours] decimal(18,2) NOT NULL,
    [OvertimeHours] decimal(18,2) NOT NULL,
    [BreakHours] decimal(18,2) NOT NULL,
    [Late] int NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Categories] (
    [CategoryId] int IDENTITY NOT NULL,
    [CategoryName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Deduction] (
    [DeductionId] int IDENTITY NOT NULL,
    [DeductionTypeId] int NOT NULL,
    [DepartmentId] int NOT NULL,
    [DesignationId] int NOT NULL,
    [DeductionPercentage] decimal(5,2) NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    [CreatedBy] nvarchar(max) NULL,
    [ModifiedAt] datetime2 NULL,
    [ModifiedBy] nvarchar(max) NULL
);

CREATE TABLE dbo.[DeductionType] (
    [DeductionTypeId] int IDENTITY NOT NULL,
    [DeductionsName] nvarchar(100) NOT NULL
);

CREATE TABLE dbo.[DepartmentLeaves] (
    [DepartmentLeavesId] int IDENTITY NOT NULL,
    [DepartmentId] int NOT NULL,
    [LeaveTypeId] int NOT NULL,
    [LeavesCount] int NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Departments] (
    [DepartmentId] int IDENTITY NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [NoOfEmployee] int NULL,
    [Status] nvarchar(max) NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[Designations] (
    [DesignationId] int IDENTITY NOT NULL,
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
    [EarningsId] int IDENTITY NOT NULL,
    [EarntypeId] int NOT NULL,
    [EarningsPercentage] decimal(18,2) NOT NULL,
    [DepartmentId] int NOT NULL,
    [DesignationId] int NOT NULL,
    [CreatedBy] nvarchar(max) NULL,
    [CreatedAt] datetime2 NULL,
    [ModifiedBy] nvarchar(max) NULL,
    [ModifiedAt] datetime2 NULL
);

CREATE TABLE dbo.[EarningType] (
    [EarntypeId] int IDENTITY NOT NULL,
    [EarningName] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[EducationDetails] (
    [EducationDetailsId] int IDENTITY NOT NULL,
    [EducationType] nvarchar(max) NOT NULL,
    [UniversityName] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL,
    [startdate] datetime NULL,
    [enddate] datetime NULL
);

CREATE TABLE dbo.[EmployeeBankDetails] (
    [BankDetailId] int IDENTITY NOT NULL,
    [BankName] nvarchar(max) NOT NULL,
    [AccountNumber] nvarchar(max) NOT NULL,
    [IFSCCode] nvarchar(max) NOT NULL,
    [BranchName] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[EmployeeDeductions] (
    [EmployeeDeductionId] int IDENTITY NOT NULL,
    [SalaryId] int NOT NULL,
    [UserId] int NOT NULL,
    [DeductionId] int NOT NULL,
    [DeductionAmount] decimal(18,2) NOT NULL
);

CREATE TABLE dbo.[EmployeeEarnings] (
    [EmployeeEarningId] int IDENTITY NOT NULL,
    [SalaryId] int NOT NULL,
    [UserId] int NOT NULL,
    [EarningId] int NOT NULL,
    [EarningAmount] decimal(18,2) NOT NULL
);

CREATE TABLE dbo.[EmployeeFamilyDetails] (
    [FamilyDetailId] int IDENTITY NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [Relation] nvarchar(max) NOT NULL,
    [DateOfBirth] datetime2 NOT NULL,
    [phone] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[EmployeePerformances] (
    [ID] int IDENTITY NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [Department] nvarchar(max) NOT NULL,
    [EmployeeId] int NOT NULL,
    [Designation] nvarchar(max) NOT NULL,
    [DateofJoin] datetime2 NOT NULL,
    [ROName] nvarchar(max) NOT NULL,
    [DateofConfirmation] datetime2 NOT NULL,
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
    [SalaryId] int IDENTITY NOT NULL,
    [UserId] int NOT NULL,
    [TotalSalary] decimal(18,2) NOT NULL,
    [NetSalary] decimal(18,2) NOT NULL,
    [CreatedDate] datetime2 NOT NULL,
    [UpdatedDate] datetime2 NULL
);

CREATE TABLE dbo.[Events] (
    [Id] int IDENTITY NOT NULL,
    [Title] nvarchar(max) NOT NULL,
    [Date] nvarchar(max) NOT NULL,
    [EventTypeId] int NOT NULL,
    [Status] nvarchar(max) NOT NULL DEFAULT (N'')
);

CREATE TABLE dbo.[EventTypes] (
    [Id] int IDENTITY NOT NULL,
    [Name] nvarchar(50) NOT NULL,
    [Color] nvarchar(20) NOT NULL
);

CREATE TABLE dbo.[Experience] (
    [ExperienceId] int IDENTITY NOT NULL,
    [DesignationName] nvarchar(max) NOT NULL,
    [FromDate] datetime2 NOT NULL,
    [ToDate] datetime2 NOT NULL,
    [UserId] int NOT NULL,
    [CompanyName] varchar(100) NULL
);

CREATE TABLE dbo.[FileUploads] (
    [id] int IDENTITY NOT NULL,
    [FileName] nvarchar(max) NOT NULL,
    [FilePath] nvarchar(max) NOT NULL,
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[GoalTrackingList] (
    [GoalTrackingId] int IDENTITY NOT NULL,
    [Subject] nvarchar(max) NOT NULL,
    [TargetAchievement] nvarchar(max) NOT NULL,
    [StartDate] datetime2 NOT NULL,
    [EndDate] datetime2 NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [GoalId] int NOT NULL
);

CREATE TABLE dbo.[GoalTypeList] (
    [GoalId] int IDENTITY NOT NULL,
    [GoalType] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[KnowledgeBaseTopics] (
    [Id] int IDENTITY NOT NULL,
    [MasterTopic] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[LeaveBalances] (
    [LeaveBalanceId] int IDENTITY NOT NULL,
    [UserId] int NOT NULL,
    [DepartmentLeavesId] int NOT NULL,
    [LeaveTypeId] int NOT NULL,
    [TotalLeaves] int NOT NULL,
    [UsedLeaves] int NOT NULL
);

CREATE TABLE dbo.[LeaveRequests] (
    [LeaveRequestId] int IDENTITY NOT NULL,
    [UserId] int NOT NULL,
    [LeaveTypeId] int NOT NULL,
    [StartDate] datetime2 NOT NULL,
    [EndDate] datetime2 NOT NULL,
    [NumberOfDays] int NOT NULL,
    [Reason] nvarchar(max) NOT NULL,
    [ApprovedBy] nvarchar(max) NULL,
    [Status] nvarchar(max) NOT NULL,
    [StatusHistory] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[MasterIndicators] (
    [MasterIndicatorId] int IDENTITY NOT NULL,
    [MasterIndicatorType] nvarchar(max) NOT NULL,
    [MasterIndicatorName] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[MasterLeaveTypes] (
    [LeaveTypeId] int IDENTITY NOT NULL,
    [LeaveType] nvarchar(max) NOT NULL,
    [Status] nvarchar(20) NOT NULL DEFAULT (N'Active')
);

CREATE TABLE dbo.[Organization] (
    [OrganizationId] int IDENTITY NOT NULL,
    [OrganizationName] nvarchar(100) NOT NULL,
    [OrganizationDescription] nvarchar(500) NOT NULL,
    [OrganizationAddress] nvarchar(max) NOT NULL,
    [OrganizationPhone] nvarchar(max) NOT NULL,
    [OrganizationEmail] nvarchar(max) NOT NULL,
    [OrganizationLogo] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[Payslips] (
    [PayslipId] int IDENTITY NOT NULL,
    [UserId] int NOT NULL,
    [Month] nvarchar(max) NOT NULL,
    [Year] int NOT NULL,
    [PayslipPath] nvarchar(max) NOT NULL,
    [GeneratedOn] datetime2 NOT NULL
);

CREATE TABLE dbo.[PerformanceAppriasal] (
    [PerformanceAppriasalId] int IDENTITY NOT NULL,
    [AppraisalDate] datetime2 NOT NULL,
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
    [PerformanceIndicatorId] int IDENTITY NOT NULL,
    [ApprovedBy] nvarchar(max) NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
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
    [ReviewId] int IDENTITY NOT NULL,
    [Name] nvarchar(max) NOT NULL,
    [Department] nvarchar(max) NOT NULL,
    [EmployeeId] int NOT NULL,
    [Designation] nvarchar(max) NOT NULL,
    [DateofJoin] datetime2 NOT NULL,
    [ROName] nvarchar(max) NOT NULL,
    [DateofConfirmation] datetime2 NOT NULL,
    [RODesignation] nvarchar(max) NOT NULL,
    [Qualification] nvarchar(max) NOT NULL,
    [PreviousyearsofExp] int NOT NULL
);

CREATE TABLE dbo.[ProjectsUser] (
    [ProjectsProjectId] int NOT NULL,
    [UsersUserId] int NOT NULL
);

CREATE TABLE dbo.[Promotion] (
    [PromotionId] int IDENTITY NOT NULL,
    [UserID] int NOT NULL,
    [DesignationFrom] nvarchar(100) NOT NULL,
    [DesignationTo] nvarchar(100) NOT NULL,
    [Date] datetime2 NOT NULL
);

CREATE TABLE dbo.[Resignation] (
    [ResignationId] int IDENTITY NOT NULL,
    [UserID] int NOT NULL,
    [DepartmentId] int NOT NULL,
    [NoticeDate] datetime2 NOT NULL,
    [ResignDate] datetime2 NOT NULL,
    [Reason] nvarchar(500) NOT NULL
);

CREATE TABLE dbo.[Role] (
    [RoleId] int IDENTITY NOT NULL,
    [RoleName] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[subTopics] (
    [Id] int IDENTITY NOT NULL,
    [Title] nvarchar(max) NOT NULL,
    [KnowledgeBaseTopicId] int NOT NULL
);

CREATE TABLE dbo.[Task] (
    [TaskId] int IDENTITY NOT NULL,
    [ProjectId] int NOT NULL,
    [Title] nvarchar(255) NOT NULL,
    [Description] nvarchar(1000) NOT NULL,
    [Status] nvarchar(50) NOT NULL,
    [Priority] nvarchar(50) NOT NULL,
    [FilePath] nvarchar(255) NULL,
    [Deadline] datetime2 NOT NULL
);

CREATE TABLE dbo.[TaskBoards] (
    [TaskBoardId] int IDENTITY NOT NULL,
    [ProjectId] int NOT NULL,
    [TaskId] int NOT NULL,
    [Percentage] int NOT NULL,
    [DueDate] datetime2 NOT NULL,
    [TasksTaskId] int NULL
);

CREATE TABLE dbo.[Taskmember] (
    [AssignedId] int IDENTITY NOT NULL,
    [TaskId] int NOT NULL DEFAULT ((0)),
    [UserId] int NOT NULL
);

CREATE TABLE dbo.[Termination] (
    [TerminationId] int IDENTITY NOT NULL,
    [UserID] int NOT NULL,
    [TerminationType] nvarchar(100) NOT NULL,
    [NoticeDate] datetime2 NOT NULL,
    [ResignDate] datetime2 NOT NULL,
    [Reason] nvarchar(500) NOT NULL
);

CREATE TABLE dbo.[TicketAttachment] (
    [AttachmentId] int IDENTITY NOT NULL,
    [TicketId] int NOT NULL,
    [FileName] nvarchar(255) NOT NULL,
    [FilePath] nvarchar(500) NOT NULL,
    [UploadedBy] int NOT NULL,
    [UploadedDate] datetime2 NOT NULL
);

CREATE TABLE dbo.[TicketHistory] (
    [HistoryId] int IDENTITY NOT NULL,
    [TicketId] int NOT NULL,
    [OldStatus] nvarchar(100) NULL,
    [NewStatus] nvarchar(100) NOT NULL,
    [ChangedBy] int NOT NULL,
    [ChangedDate] datetime2 NOT NULL DEFAULT (sysdatetime()),
    [Remarks] nvarchar(max) NULL
);

CREATE TABLE dbo.[TicketReplies] (
    [ReplyId] int IDENTITY NOT NULL,
    [TicketId] int NOT NULL,
    [ReplyMessage] nvarchar(500) NOT NULL,
    [RepliedBy] nvarchar(100) NOT NULL,
    [RepliedAt] datetime2 NOT NULL
);

CREATE TABLE dbo.[TicketResolution] (
    [ResolutionId] int IDENTITY NOT NULL,
    [TicketId] int NOT NULL,
    [ResolvedBy] int NOT NULL,
    [Solution] nvarchar(max) NOT NULL,
    [ResolutionNotes] nvarchar(max) NULL,
    [ResolvedDate] datetime2 NOT NULL
);

CREATE TABLE dbo.[Tickets] (
    [TicketId] int IDENTITY NOT NULL,
    [TicketTitle] nvarchar(200) NOT NULL,
    [EventCategory] nvarchar(max) NOT NULL,
    [Subject] nvarchar(200) NOT NULL,
    [AssignedBy] int NULL,
    [AssignedTo] int NULL,
    [TicketDescription] nvarchar(max) NOT NULL,
    [Priority] nvarchar(50) NOT NULL,
    [Status] nvarchar(50) NOT NULL,
    [Visibility] nvarchar(10) NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    [TicketNo] nvarchar(30) NULL,
    [RaisedBy] int NULL,
    [AssignedDate] datetime2 NULL,
    [StartedDate] datetime2 NULL,
    [ResolvedDate] datetime2 NULL,
    [ClosedDate] datetime2 NULL
);

CREATE TABLE dbo.[Timesheets] (
    [TimesheetId] int IDENTITY NOT NULL,
    [UserId] int NOT NULL,
    [Date] datetime2 NOT NULL,
    [WorkHours] decimal(12,2) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [CreatedBy] nvarchar(max) NOT NULL,
    [CreatedAt] datetime2 NOT NULL,
    [ApprovedBy] nvarchar(max) NULL,
    [ApprovedAt] datetime2 NULL,
    [ProjectId] int NOT NULL
);

CREATE TABLE dbo.[Trainer] (
    [TrainerId] int IDENTITY NOT NULL,
    [FirstName] nvarchar(max) NOT NULL,
    [LastName] nvarchar(max) NOT NULL,
    [Role] nvarchar(max) NOT NULL,
    [Email] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [Phone] bigint NOT NULL DEFAULT (CONVERT([bigint],(0))),
    [ProfilePicture] nvarchar(max) NULL
);

CREATE TABLE dbo.[Training] (
    [TrainingId] int IDENTITY NOT NULL,
    [TrainerId] int NOT NULL,
    [TrainingTypeId] int NOT NULL,
    [UserId] int NOT NULL,
    [TrainingCost] decimal(18,2) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL,
    [StartDate] datetime2 NOT NULL,
    [EndDate] datetime2 NOT NULL,
    [CreatedAt] datetime NULL,
    [CreatedBy] nvarchar(255) NULL,
    [ModifiedBy] nvarchar(255) NULL,
    [ModifiedAt] datetime NULL
);

CREATE TABLE dbo.[TrainingType] (
    [TrainingTypeId] int IDENTITY NOT NULL,
    [TrainingTypeName] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NOT NULL,
    [Status] nvarchar(max) NOT NULL
);

CREATE TABLE dbo.[User] (
    [UserId] int IDENTITY NOT NULL,
    [FirstName] nvarchar(max) NOT NULL,
    [LastName] nvarchar(max) NOT NULL,
    [Email] nvarchar(max) NOT NULL,
    [PasswordHash] nvarchar(max) NOT NULL,
    [PhoneNumber] nvarchar(max) NOT NULL,
    [RoleId] int NOT NULL,
    [DepartmentId] int NULL,
    [DesignationtId] int NULL,
    [DateOfJoining] datetime2 NOT NULL,
    [DateOfBirth] datetime2 NOT NULL,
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

ALTER TABLE dbo.[Activiti] ADD PRIMARY KEY ([ActivityId]);
ALTER TABLE dbo.[addAdminDocNames] ADD PRIMARY KEY ([Id]);
ALTER TABLE dbo.[addEmployeeDocNames] ADD PRIMARY KEY ([Id]);
ALTER TABLE dbo.[AdminDocuments] ADD PRIMARY KEY ([AdminDocId]);
ALTER TABLE dbo.[AllProjects] ADD PRIMARY KEY ([ProjectId]);
CREATE INDEX [IX_Attendance_UserId] ON dbo.[Attendance] ([UserId]);
ALTER TABLE dbo.[Attendance] ADD PRIMARY KEY ([AttendanceId]);
ALTER TABLE dbo.[Categories] ADD PRIMARY KEY ([CategoryId]);
CREATE INDEX [IX_Deduction_DeductionTypeId] ON dbo.[Deduction] ([DeductionTypeId]);
CREATE INDEX [IX_Deduction_DepartmentId] ON dbo.[Deduction] ([DepartmentId]);
CREATE INDEX [IX_Deduction_DesignationId] ON dbo.[Deduction] ([DesignationId]);
ALTER TABLE dbo.[Deduction] ADD PRIMARY KEY ([DeductionId]);
ALTER TABLE dbo.[DeductionType] ADD PRIMARY KEY ([DeductionTypeId]);
CREATE INDEX [IX_DepartmentLeaves_DepartmentId] ON dbo.[DepartmentLeaves] ([DepartmentId]);
CREATE INDEX [IX_DepartmentLeaves_LeaveTypeId] ON dbo.[DepartmentLeaves] ([LeaveTypeId]);
ALTER TABLE dbo.[DepartmentLeaves] ADD PRIMARY KEY ([DepartmentLeavesId]);
ALTER TABLE dbo.[Departments] ADD PRIMARY KEY ([DepartmentId]);
CREATE INDEX [IX_Designations_DepartmentId] ON dbo.[Designations] ([DepartmentId]);
ALTER TABLE dbo.[Designations] ADD PRIMARY KEY ([DesignationId]);
CREATE INDEX [IX_Earning_DepartmentId] ON dbo.[Earning] ([DepartmentId]);
CREATE INDEX [IX_Earning_DesignationId] ON dbo.[Earning] ([DesignationId]);
CREATE INDEX [IX_Earning_EarntypeId] ON dbo.[Earning] ([EarntypeId]);
ALTER TABLE dbo.[Earning] ADD PRIMARY KEY ([EarningsId]);
ALTER TABLE dbo.[EarningType] ADD PRIMARY KEY ([EarntypeId]);
CREATE INDEX [IX_EducationDetails_UserId] ON dbo.[EducationDetails] ([UserId]);
ALTER TABLE dbo.[EducationDetails] ADD PRIMARY KEY ([EducationDetailsId]);
CREATE INDEX [IX_EmployeeBankDetails_UserId] ON dbo.[EmployeeBankDetails] ([UserId]);
ALTER TABLE dbo.[EmployeeBankDetails] ADD PRIMARY KEY ([BankDetailId]);
CREATE INDEX [IX_EmployeeDeductions_DeductionId] ON dbo.[EmployeeDeductions] ([DeductionId]);
CREATE INDEX [IX_EmployeeDeductions_SalaryId] ON dbo.[EmployeeDeductions] ([SalaryId]);
ALTER TABLE dbo.[EmployeeDeductions] ADD PRIMARY KEY ([EmployeeDeductionId]);
CREATE INDEX [IX_EmployeeEarnings_EarningId] ON dbo.[EmployeeEarnings] ([EarningId]);
CREATE INDEX [IX_EmployeeEarnings_SalaryId] ON dbo.[EmployeeEarnings] ([SalaryId]);
ALTER TABLE dbo.[EmployeeEarnings] ADD PRIMARY KEY ([EmployeeEarningId]);
CREATE INDEX [IX_EmployeeFamilyDetails_UserId] ON dbo.[EmployeeFamilyDetails] ([UserId]);
ALTER TABLE dbo.[EmployeeFamilyDetails] ADD PRIMARY KEY ([FamilyDetailId]);
ALTER TABLE dbo.[EmployeePerformances] ADD PRIMARY KEY ([ID]);
CREATE INDEX [IX_EmployeeSalaries_UserId] ON dbo.[EmployeeSalaries] ([UserId]);
ALTER TABLE dbo.[EmployeeSalaries] ADD PRIMARY KEY ([SalaryId]);
ALTER TABLE dbo.[Events] ADD PRIMARY KEY ([Id]);
ALTER TABLE dbo.[EventTypes] ADD PRIMARY KEY ([Id]);
CREATE INDEX [IX_Experience_UserId] ON dbo.[Experience] ([UserId]);
ALTER TABLE dbo.[Experience] ADD PRIMARY KEY ([ExperienceId]);
CREATE INDEX [IX_FileUploads_UserId] ON dbo.[FileUploads] ([UserId]);
ALTER TABLE dbo.[FileUploads] ADD PRIMARY KEY ([id]);
CREATE INDEX [IX_GoalTrackingList_GoalId] ON dbo.[GoalTrackingList] ([GoalId]);
ALTER TABLE dbo.[GoalTrackingList] ADD PRIMARY KEY ([GoalTrackingId]);
ALTER TABLE dbo.[GoalTypeList] ADD PRIMARY KEY ([GoalId]);
ALTER TABLE dbo.[KnowledgeBaseTopics] ADD PRIMARY KEY ([Id]);
CREATE INDEX [IX_LeaveBalances_DepartmentLeavesId] ON dbo.[LeaveBalances] ([DepartmentLeavesId]);
CREATE INDEX [IX_LeaveBalances_LeaveTypeId] ON dbo.[LeaveBalances] ([LeaveTypeId]);
CREATE INDEX [IX_LeaveBalances_UserId] ON dbo.[LeaveBalances] ([UserId]);
ALTER TABLE dbo.[LeaveBalances] ADD PRIMARY KEY ([LeaveBalanceId]);
CREATE INDEX [IX_LeaveRequests_LeaveTypeId] ON dbo.[LeaveRequests] ([LeaveTypeId]);
CREATE INDEX [IX_LeaveRequests_UserId] ON dbo.[LeaveRequests] ([UserId]);
ALTER TABLE dbo.[LeaveRequests] ADD PRIMARY KEY ([LeaveRequestId]);
ALTER TABLE dbo.[MasterIndicators] ADD PRIMARY KEY ([MasterIndicatorId]);
ALTER TABLE dbo.[MasterLeaveTypes] ADD PRIMARY KEY ([LeaveTypeId]);
ALTER TABLE dbo.[Organization] ADD PRIMARY KEY ([OrganizationId]);
CREATE INDEX [IX_Payslips_UserId] ON dbo.[Payslips] ([UserId]);
ALTER TABLE dbo.[Payslips] ADD PRIMARY KEY ([PayslipId]);
CREATE INDEX [IX_PerformanceAppriasal_DepartmentId] ON dbo.[PerformanceAppriasal] ([DepartmentId]);
CREATE INDEX [IX_PerformanceAppriasal_DesignationId] ON dbo.[PerformanceAppriasal] ([DesignationId]);
CREATE INDEX [IX_PerformanceAppriasal_UserId] ON dbo.[PerformanceAppriasal] ([UserId]);
ALTER TABLE dbo.[PerformanceAppriasal] ADD PRIMARY KEY ([PerformanceAppriasalId]);
CREATE INDEX [IX_PerformanceIndicators_DepartmentId] ON dbo.[PerformanceIndicators] ([DepartmentId]);
CREATE INDEX [IX_PerformanceIndicators_DesignationId] ON dbo.[PerformanceIndicators] ([DesignationId]);
ALTER TABLE dbo.[PerformanceIndicators] ADD PRIMARY KEY ([PerformanceIndicatorId]);
ALTER TABLE dbo.[PerformanceReviews] ADD PRIMARY KEY ([ReviewId]);
CREATE INDEX [IX_ProjectsUser_UsersUserId] ON dbo.[ProjectsUser] ([UsersUserId]);
ALTER TABLE dbo.[ProjectsUser] ADD PRIMARY KEY ([ProjectsProjectId], [UsersUserId]);
CREATE INDEX [IX_Promotion_UserID] ON dbo.[Promotion] ([UserID]);
ALTER TABLE dbo.[Promotion] ADD PRIMARY KEY ([PromotionId]);
CREATE INDEX [IX_Resignation_DepartmentId] ON dbo.[Resignation] ([DepartmentId]);
CREATE INDEX [IX_Resignation_UserID] ON dbo.[Resignation] ([UserID]);
ALTER TABLE dbo.[Resignation] ADD PRIMARY KEY ([ResignationId]);
ALTER TABLE dbo.[Role] ADD PRIMARY KEY ([RoleId]);
CREATE INDEX [IX_subTopics_KnowledgeBaseTopicId] ON dbo.[subTopics] ([KnowledgeBaseTopicId]);
ALTER TABLE dbo.[subTopics] ADD PRIMARY KEY ([Id]);
CREATE INDEX [IX_Task_ProjectId] ON dbo.[Task] ([ProjectId]);
ALTER TABLE dbo.[Task] ADD PRIMARY KEY ([TaskId]);
CREATE INDEX [IX_TaskBoards_ProjectId] ON dbo.[TaskBoards] ([ProjectId]);
CREATE INDEX [IX_TaskBoards_TaskId] ON dbo.[TaskBoards] ([TaskId]);
CREATE INDEX [IX_TaskBoards_TasksTaskId] ON dbo.[TaskBoards] ([TasksTaskId]);
ALTER TABLE dbo.[TaskBoards] ADD PRIMARY KEY ([TaskBoardId]);
CREATE INDEX [IX_Taskmember_TaskId] ON dbo.[Taskmember] ([TaskId]);
CREATE INDEX [IX_Taskmember_UserId] ON dbo.[Taskmember] ([UserId]);
ALTER TABLE dbo.[Taskmember] ADD PRIMARY KEY ([AssignedId]);
CREATE INDEX [IX_Termination_UserID] ON dbo.[Termination] ([UserID]);
ALTER TABLE dbo.[Termination] ADD PRIMARY KEY ([TerminationId]);
ALTER TABLE dbo.[TicketAttachment] ADD PRIMARY KEY ([AttachmentId]);
ALTER TABLE dbo.[TicketHistory] ADD PRIMARY KEY ([HistoryId]);
CREATE INDEX [IX_TicketReplies_TicketId] ON dbo.[TicketReplies] ([TicketId]);
ALTER TABLE dbo.[TicketReplies] ADD PRIMARY KEY ([ReplyId]);
ALTER TABLE dbo.[TicketResolution] ADD PRIMARY KEY ([ResolutionId]);
CREATE INDEX [IX_Tickets_AssignedBy] ON dbo.[Tickets] ([AssignedBy]);
CREATE INDEX [IX_Tickets_AssignedTo] ON dbo.[Tickets] ([AssignedTo]);
ALTER TABLE dbo.[Tickets] ADD PRIMARY KEY ([TicketId]);
CREATE INDEX [IX_Timesheets_ProjectId] ON dbo.[Timesheets] ([ProjectId]);
CREATE INDEX [IX_Timesheets_UserId] ON dbo.[Timesheets] ([UserId]);
ALTER TABLE dbo.[Timesheets] ADD PRIMARY KEY ([TimesheetId]);
ALTER TABLE dbo.[Trainer] ADD PRIMARY KEY ([TrainerId]);
CREATE INDEX [IX_Training_TrainerId] ON dbo.[Training] ([TrainerId]);
CREATE INDEX [IX_Training_TrainingTypeId] ON dbo.[Training] ([TrainingTypeId]);
CREATE INDEX [IX_Training_UserId] ON dbo.[Training] ([UserId]);
ALTER TABLE dbo.[Training] ADD PRIMARY KEY ([TrainingId]);
ALTER TABLE dbo.[TrainingType] ADD PRIMARY KEY ([TrainingTypeId]);
CREATE INDEX [IX_User_DepartmentId] ON dbo.[User] ([DepartmentId]);
CREATE INDEX [IX_User_DesignationtId] ON dbo.[User] ([DesignationtId]);
CREATE INDEX [IX_User_RoleId] ON dbo.[User] ([RoleId]);
CREATE INDEX [IX_User_RoleId1] ON dbo.[User] ([RoleId1]);
ALTER TABLE dbo.[User] ADD PRIMARY KEY ([UserId]);
ALTER TABLE dbo.[TicketAttachment] ADD CONSTRAINT [FK__TicketAtt__Ticke__1D4655FB] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[TicketHistory] ADD CONSTRAINT [FK__TicketHis__Ticke__1699586C] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[TicketResolution] ADD CONSTRAINT [FK__TicketRes__Ticke__1A69E950] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[Attendance] ADD CONSTRAINT [FK_Attendance_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [FK_Deduction_DeductionType_DeductionTypeId] FOREIGN KEY ([DeductionTypeId]) REFERENCES dbo.[DeductionType] ([DeductionTypeId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [FK_Deduction_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Deduction] ADD CONSTRAINT [FK_Deduction_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE;
ALTER TABLE dbo.[DepartmentLeaves] ADD CONSTRAINT [FK_DepartmentLeaves_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE;
ALTER TABLE dbo.[DepartmentLeaves] ADD CONSTRAINT [FK_DepartmentLeaves_MasterLeaveTypes_LeaveTypeId] FOREIGN KEY ([LeaveTypeId]) REFERENCES dbo.[MasterLeaveTypes] ([LeaveTypeId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[Designations] ADD CONSTRAINT [FK_Designations_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[Earning] ADD CONSTRAINT [FK_Earning_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Earning] ADD CONSTRAINT [FK_Earning_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Earning] ADD CONSTRAINT [FK_Earning_EarningType_EarntypeId] FOREIGN KEY ([EarntypeId]) REFERENCES dbo.[EarningType] ([EarntypeId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EducationDetails] ADD CONSTRAINT [FK_EducationDetails_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeBankDetails] ADD CONSTRAINT [FK_EmployeeBankDetails_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeDeductions] ADD CONSTRAINT [FK_EmployeeDeductions_Deduction_DeductionId] FOREIGN KEY ([DeductionId]) REFERENCES dbo.[Deduction] ([DeductionId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeDeductions] ADD CONSTRAINT [FK_EmployeeDeductions_EmployeeSalaries_SalaryId] FOREIGN KEY ([SalaryId]) REFERENCES dbo.[EmployeeSalaries] ([SalaryId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeEarnings] ADD CONSTRAINT [FK_EmployeeEarnings_Earning_EarningId] FOREIGN KEY ([EarningId]) REFERENCES dbo.[Earning] ([EarningsId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeEarnings] ADD CONSTRAINT [FK_EmployeeEarnings_EmployeeSalaries_SalaryId] FOREIGN KEY ([SalaryId]) REFERENCES dbo.[EmployeeSalaries] ([SalaryId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeFamilyDetails] ADD CONSTRAINT [FK_EmployeeFamilyDetails_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[EmployeeSalaries] ADD CONSTRAINT [FK_EmployeeSalaries_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Experience] ADD CONSTRAINT [FK_Experience_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[FileUploads] ADD CONSTRAINT [FK_FileUploads_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[GoalTrackingList] ADD CONSTRAINT [FK_GoalTrackingList_GoalTypeList_GoalId] FOREIGN KEY ([GoalId]) REFERENCES dbo.[GoalTypeList] ([GoalId]) ON DELETE CASCADE;
ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [FK_LeaveBalances_DepartmentLeaves_DepartmentLeavesId] FOREIGN KEY ([DepartmentLeavesId]) REFERENCES dbo.[DepartmentLeaves] ([DepartmentLeavesId]) ON DELETE CASCADE;
ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [FK_LeaveBalances_MasterLeaveTypes_LeaveTypeId] FOREIGN KEY ([LeaveTypeId]) REFERENCES dbo.[MasterLeaveTypes] ([LeaveTypeId]) ON DELETE CASCADE;
ALTER TABLE dbo.[LeaveBalances] ADD CONSTRAINT [FK_LeaveBalances_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[LeaveRequests] ADD CONSTRAINT [FK_LeaveRequests_MasterLeaveTypes_LeaveTypeId] FOREIGN KEY ([LeaveTypeId]) REFERENCES dbo.[MasterLeaveTypes] ([LeaveTypeId]) ON DELETE CASCADE;
ALTER TABLE dbo.[LeaveRequests] ADD CONSTRAINT [FK_LeaveRequests_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Payslips] ADD CONSTRAINT [FK_Payslips_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [FK_PerformanceAppriasal_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [FK_PerformanceAppriasal_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE;
ALTER TABLE dbo.[PerformanceAppriasal] ADD CONSTRAINT [FK_PerformanceAppriasal_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[PerformanceIndicators] ADD CONSTRAINT [FK_PerformanceIndicators_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[PerformanceIndicators] ADD CONSTRAINT [FK_PerformanceIndicators_Designations_DesignationId] FOREIGN KEY ([DesignationId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE CASCADE;
ALTER TABLE dbo.[ProjectsUser] ADD CONSTRAINT [FK_ProjectsUser_AllProjects_ProjectsProjectId] FOREIGN KEY ([ProjectsProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE CASCADE;
ALTER TABLE dbo.[ProjectsUser] ADD CONSTRAINT [FK_ProjectsUser_User_UsersUserId] FOREIGN KEY ([UsersUserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Promotion] ADD CONSTRAINT [FK_Promotion_User_UserID] FOREIGN KEY ([UserID]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Resignation] ADD CONSTRAINT [FK_Resignation_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Resignation] ADD CONSTRAINT [FK_Resignation_User_UserID] FOREIGN KEY ([UserID]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[subTopics] ADD CONSTRAINT [FK_subTopics_KnowledgeBaseTopics_KnowledgeBaseTopicId] FOREIGN KEY ([KnowledgeBaseTopicId]) REFERENCES dbo.[KnowledgeBaseTopics] ([Id]) ON DELETE CASCADE;
ALTER TABLE dbo.[Task] ADD CONSTRAINT [FK_Task_AllProjects_ProjectId] FOREIGN KEY ([ProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [FK_TaskBoards_AllProjects_ProjectId] FOREIGN KEY ([ProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [FK_TaskBoards_Task_TaskId] FOREIGN KEY ([TaskId]) REFERENCES dbo.[Task] ([TaskId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[TaskBoards] ADD CONSTRAINT [FK_TaskBoards_Task_TasksTaskId] FOREIGN KEY ([TasksTaskId]) REFERENCES dbo.[Task] ([TaskId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[Taskmember] ADD CONSTRAINT [FK_Taskmember_Task_TaskId] FOREIGN KEY ([TaskId]) REFERENCES dbo.[Task] ([TaskId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Taskmember] ADD CONSTRAINT [FK_Taskmember_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Termination] ADD CONSTRAINT [FK_Termination_User_UserID] FOREIGN KEY ([UserID]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[TicketReplies] ADD CONSTRAINT [FK_TicketReplies_Tickets_TicketId] FOREIGN KEY ([TicketId]) REFERENCES dbo.[Tickets] ([TicketId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Tickets] ADD CONSTRAINT [FK_Tickets_User_AssignedBy] FOREIGN KEY ([AssignedBy]) REFERENCES dbo.[User] ([UserId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[Tickets] ADD CONSTRAINT [FK_Tickets_User_AssignedTo] FOREIGN KEY ([AssignedTo]) REFERENCES dbo.[User] ([UserId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[Timesheets] ADD CONSTRAINT [FK_Timesheets_AllProjects_ProjectId] FOREIGN KEY ([ProjectId]) REFERENCES dbo.[AllProjects] ([ProjectId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Timesheets] ADD CONSTRAINT [FK_Timesheets_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Training] ADD CONSTRAINT [FK_Training_Trainer_TrainerId] FOREIGN KEY ([TrainerId]) REFERENCES dbo.[Trainer] ([TrainerId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Training] ADD CONSTRAINT [FK_Training_TrainingType_TrainingTypeId] FOREIGN KEY ([TrainingTypeId]) REFERENCES dbo.[TrainingType] ([TrainingTypeId]) ON DELETE CASCADE;
ALTER TABLE dbo.[Training] ADD CONSTRAINT [FK_Training_User_UserId] FOREIGN KEY ([UserId]) REFERENCES dbo.[User] ([UserId]) ON DELETE CASCADE;
ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Departments_DepartmentId] FOREIGN KEY ([DepartmentId]) REFERENCES dbo.[Departments] ([DepartmentId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Designations_DesignationtId] FOREIGN KEY ([DesignationtId]) REFERENCES dbo.[Designations] ([DesignationId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Role_RoleId] FOREIGN KEY ([RoleId]) REFERENCES dbo.[Role] ([RoleId]) ON DELETE NO ACTION;
ALTER TABLE dbo.[User] ADD CONSTRAINT [FK_User_Role_RoleId1] FOREIGN KEY ([RoleId1]) REFERENCES dbo.[Role] ([RoleId]) ON DELETE NO ACTION;
