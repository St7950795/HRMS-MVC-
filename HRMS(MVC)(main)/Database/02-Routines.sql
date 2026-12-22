CREATE   FUNCTION dbo.HrmsFs_TicketActorRole(@ActorId int)
RETURNS nvarchar(50)
AS
BEGIN
    RETURN (SELECT r.RoleName FROM dbo.[User] u JOIN dbo.[Role] r ON r.RoleId = u.RoleId
            WHERE u.UserId = @ActorId AND u.[Status] = 'Active');
END;
GO

CREATE   FUNCTION dbo.HrmsFs_CanReadTicket(@ActorId int, @TicketId int)
RETURNS bit
AS
BEGIN
    DECLARE @Role nvarchar(50) = dbo.HrmsFs_TicketActorRole(@ActorId);
    IF @Role IS NULL RETURN 0;

    IF EXISTS
    (
        SELECT 1 FROM dbo.Tickets t
        JOIN dbo.[User] actor ON actor.UserId = @ActorId
        LEFT JOIN dbo.[User] owner ON owner.UserId = t.RaisedBy
        WHERE t.TicketId = @TicketId
          AND (@Role = 'Admin' OR t.RaisedBy = @ActorId OR t.AssignedTo = @ActorId
               OR (@Role = 'Manager' AND t.Visibility = 'Public' AND owner.DepartmentId = actor.DepartmentId))
    ) RETURN 1;
    RETURN 0;
END;
GO

CREATE   PROC AddAdminTicketReply
    @TicketId INT,
    @Message NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO TicketReplies (TicketId, ReplyMessage, RepliedBy, RepliedAt)
    VALUES (@TicketId, @Message, 'admin', SYSDATETIME())
END
GO

CREATE   PROCEDURE dbo.AddProject
    @ProjectName  nvarchar(255),
    @ClientName   nvarchar(255),
    @Description  nvarchar(1000),
    @StartDate    datetime2(7),
    @EndDate      datetime2(7),
    @Priority     nvarchar(50),
    @ProjectValue float,
    @PriceType    nvarchar(50),
    @Status       nvarchar(50),
    @ManagerName  nvarchar(max),
    @ProjectId    int = NULL,
    @LogoPath     nvarchar(255) = NULL,
    @FilePath     nvarchar(255) = NULL,
    @TeamMembers  xml = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @EndDate < @StartDate
        THROW 50001, 'End date must be on or after the start date.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @ProjectId IS NULL
        BEGIN
            INSERT INTO dbo.AllProjects
            (
                ProjectName, ClientName, Description, StartDate, EndDate,
                Priority, ProjectValue, PriceType, Status, ManagerName,
                FilePath, LogoPath
            )
            VALUES
            (
                @ProjectName, @ClientName, @Description, @StartDate, @EndDate,
                @Priority, @ProjectValue, @PriceType, @Status, @ManagerName,
                COALESCE(@FilePath, N''), COALESCE(@LogoPath, N'')
            );

            SET @ProjectId = CONVERT(int, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            UPDATE dbo.AllProjects
            SET ProjectName  = @ProjectName,
                ClientName   = @ClientName,
                Description  = @Description,
                StartDate    = @StartDate,
                EndDate      = @EndDate,
                Priority     = @Priority,
                ProjectValue = @ProjectValue,
                PriceType    = @PriceType,
                Status       = @Status,
                ManagerName  = @ManagerName,
                FilePath     = COALESCE(@FilePath, FilePath),
                LogoPath     = COALESCE(@LogoPath, LogoPath)
            WHERE ProjectId = @ProjectId;

            IF @@ROWCOUNT = 0
                THROW 50002, 'The project no longer exists.', 1;
        END;

        IF @TeamMembers IS NOT NULL
        BEGIN
            DELETE FROM dbo.ProjectsUser
            WHERE ProjectsProjectId = @ProjectId;

            INSERT INTO dbo.ProjectsUser (ProjectsProjectId, UsersUserId)
            SELECT DISTINCT
                @ProjectId,
                selected.MemberId.value('(text())[1]', 'int')
            FROM @TeamMembers.nodes('/Members/Id') AS selected(MemberId);
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

CREATE   PROCEDURE dbo.AddTask
    @ProjectId  int,
    @Title      nvarchar(255),
    @Description nvarchar(1000),
    @Status     nvarchar(50),
    @Priority   nvarchar(50),
    @Deadline   datetime2(7),
    @FilePath   nvarchar(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Title)), N'') IS NULL
        THROW 50001, 'Enter a task title.', 1;

    IF @Deadline IS NULL
        THROW 50002, 'Select a task deadline.', 1;

    IF @Status IS NULL OR @Status NOT IN
        (N'Pending', N'Inprogress', N'Completed', N'Onhold')
        THROW 50003, 'Select a valid task status.', 1;

    IF @Priority IS NULL OR @Priority NOT IN (N'High', N'Medium', N'Low')
        THROW 50004, 'Select a valid task priority.', 1;

    INSERT INTO dbo.Task
        (ProjectId, Title, Description, Status, Priority, Deadline, FilePath)
    SELECT
        p.ProjectId, LTRIM(RTRIM(@Title)), @Description,
        @Status, @Priority, @Deadline, @FilePath
    FROM dbo.AllProjects AS p
    WHERE p.ProjectId = @ProjectId
      AND p.Status = N'Active';

    IF @@ROWCOUNT = 0
        THROW 50005, 'Select an active project.', 1;

    SELECT CAST(SCOPE_IDENTITY() AS int) AS TaskId;
END;
GO

CREATE   PROC AddTicketReply
    @TicketId INT,
    @UserId INT,
    @Message NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO TicketReplies (TicketId, ReplyMessage, RepliedBy, RepliedAt)
    SELECT @TicketId, @Message, FirstName + ' ' + LastName, SYSDATETIME()
    FROM [User] WHERE UserId = @UserId
END
GO

CREATE   PROCEDURE dbo.AllTaks
    @Priority nvarchar(50) = N'All',
    @DueDate date = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT p.ProjectId, p.ProjectName, p.LogoPath,
           p.EndDate AS Deadline, p.ProjectValue,
           COALESCE(DATEDIFF_BIG(MILLISECOND, p.StartDate, p.EndDate)
                    / 3600000.0, 0) AS TotalHours,
           c.TotalTasks, c.CompletedTasks,
           CAST(COALESCE(100.0 * c.CompletedTasks / NULLIF(c.TotalTasks, 0), 0)
                AS decimal(5, 2)) AS CompletionPercentage
    FROM dbo.AllProjects AS p
    CROSS APPLY (
        SELECT COUNT(*) AS TotalTasks,
               COUNT(CASE WHEN t.Status = N'Completed' THEN 1 END) AS CompletedTasks
        FROM dbo.Task AS t
        WHERE t.ProjectId = p.ProjectId
    ) AS c
    WHERE p.Status = N'Active'
      AND (@Priority = N'All'
           OR COALESCE(NULLIF(p.Priority, N''), N'Medium') = @Priority)
      AND (@DueDate IS NULL OR CAST(p.EndDate AS date) = @DueDate)
    ORDER BY p.ProjectId;
END;
GO

CREATE   PROC AssignTicket
    @TicketId INT,
    @AssignedTo INT,
    @AssignedBy INT,
    @Comment NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET AssignedTo = @AssignedTo, AssignedBy = @AssignedBy,
        AssignedDate = SYSDATETIME(), Status = 'Assigned'
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Assigned', @AssignedBy, @Comment)

    IF @Comment <> ''
        INSERT INTO TicketReplies (TicketId, ReplyMessage, RepliedBy, RepliedAt)
        SELECT @TicketId, @Comment, FirstName + ' ' + LastName, SYSDATETIME()
        FROM [User] WHERE UserId = @AssignedBy
END
GO

CREATE   PROC AssignTicketByAdmin
    @TicketId INT,
    @AssignedTo INT,
    @Comment NVARCHAR(MAX)
AS
BEGIN
    DECLARE @AdminId INT
    SELECT TOP 1 @AdminId = UserId FROM [User] WHERE FirstName = 'admin'

    IF @AdminId IS NULL
        SET @AdminId = @AssignedTo

    EXEC AssignTicket @TicketId, @AssignedTo, @AdminId, @Comment
END
GO

CREATE   PROC AssignTicketByManager
    @TicketId INT,
    @AssignedTo INT,
    @Comment NVARCHAR(MAX)
AS
BEGIN
    DECLARE @ManagerId INT
    SELECT TOP 1 @ManagerId = UserId FROM [User]
    WHERE FirstName = 'Krish' AND LastName = 'Kheloji'

    EXEC AssignTicket @TicketId, @AssignedTo, @ManagerId, @Comment
END
GO

CREATE   PROC CloseTicket
    @TicketId INT,
    @UserId INT
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET Status = 'Closed', ClosedDate = SYSDATETIME()
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Closed', @UserId, 'Solution accepted')
END
GO

CREATE   PROCEDURE dbo.DeleteProject
    @ProjectId int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.AllProjects
    WHERE ProjectId = @ProjectId
      AND NOT EXISTS (
          SELECT 1 FROM dbo.ProjectsUser WITH (HOLDLOCK)
          WHERE ProjectsProjectId = @ProjectId
      )
      AND NOT EXISTS (
          SELECT 1 FROM dbo.[Task] WITH (HOLDLOCK)
          WHERE ProjectId = @ProjectId
      )
      AND NOT EXISTS (
          SELECT 1 FROM dbo.TaskBoards WITH (HOLDLOCK)
          WHERE ProjectId = @ProjectId
      )
      AND NOT EXISTS (
          SELECT 1 FROM dbo.Timesheets WITH (HOLDLOCK)
          WHERE ProjectId = @ProjectId
      );

    SELECT @@ROWCOUNT;
END;
GO

CREATE   PROC DeletePromotion
@PromotionId INT
AS
BEGIN
    DELETE FROM Promotion
    WHERE PromotionId = @PromotionId
END
GO

CREATE   PROC DeleteResignation
@ResignationId INT
AS
BEGIN
    DELETE FROM Resignation
    WHERE ResignationId = @ResignationId
END
GO

CREATE   PROC DeleteTermination
    @TerminationId INT
AS
BEGIN
    DELETE FROM Termination
    WHERE TerminationId = @TerminationId
END
GO

CREATE   PROCEDURE dbo.GetActiveTaskBoardProjects
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ProjectId, ProjectName
    FROM dbo.AllProjects
    WHERE Status = 'Active'
    ORDER BY ProjectName, ProjectId;
END;
GO

CREATE   PROC GetAssignableEmployees
    @TicketId INT
AS
BEGIN
    DECLARE @ManagerId INT
    DECLARE @SenderId INT

    SELECT TOP 1 @ManagerId = UserId FROM [User]
    WHERE FirstName = 'Krish' AND LastName = 'Kheloji'

    SELECT @SenderId = RaisedBy FROM Tickets WHERE TicketId = @TicketId

    SELECT UserId, FirstName + ' ' + LastName AS EmployeeName
    FROM [User]
    WHERE UserId <> ISNULL(@ManagerId, 0)
      AND UserId <> ISNULL(@SenderId, 0)
    ORDER BY FirstName
END
GO

CREATE   PROC GetDesignations
AS
BEGIN
    SELECT DesignationId,Name
    FROM Designations
END
GO

CREATE   PROC GetEmployees
AS
BEGIN
    SELECT UserId,FirstName + ' ' + LastName AS FullName
    FROM [User]
END
GO

CREATE   PROC GetMyTickets
    @Mode NVARCHAR(20),
    @UserId INT
AS
BEGIN
    SELECT t.TicketId, t.TicketNo, t.TicketTitle,
           CAST(t.EventCategory AS NVARCHAR(100)) AS EventCategory,
           t.Subject, t.TicketDescription, t.Priority, t.Status, t.CreatedAt,
           r.FirstName + ' ' + r.LastName AS RaisedByName,
           a.FirstName + ' ' + a.LastName AS AssignedToName,
           m.FirstName + ' ' + m.LastName AS AssignedByName,
           (SELECT COUNT(*) FROM TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM Tickets t
    LEFT JOIN [User] r ON t.RaisedBy = r.UserId
    LEFT JOIN [User] a ON t.AssignedTo = a.UserId
    LEFT JOIN [User] m ON t.AssignedBy = m.UserId
    WHERE (@Mode = 'Raised' AND t.RaisedBy = @UserId)
       OR (@Mode = 'Assigned' AND t.AssignedTo = @UserId)
    ORDER BY t.TicketId DESC
END
GO

CREATE   PROC GetNextTicketNo
AS
BEGIN
    SELECT 'TKT-' + CAST(10000 + CAST(IDENT_CURRENT('Tickets') AS INT) + 1 AS NVARCHAR(10)) AS NextNo
END
GO

CREATE   PROCEDURE dbo.GetProjectForEdit
    @ProjectId int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ProjectName, ClientName, Description, StartDate, EndDate,
           Priority, ProjectValue, PriceType, Status, ManagerName
    FROM dbo.AllProjects
    WHERE ProjectId = @ProjectId;
END;
GO

CREATE   PROCEDURE dbo.GetProjectList
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.ProjectId,
        p.ProjectName,
        p.Description,
        p.ManagerName,
        p.EndDate,
        p.Priority,
        p.Status,
        (
            SELECT COUNT(*)
            FROM dbo.ProjectsUser AS pu
            WHERE pu.ProjectsProjectId = p.ProjectId
        ) AS MemberCount,
        taskCounts.CompletedTasks,
        taskCounts.TotalTasks
    FROM dbo.AllProjects AS p
    CROSS APPLY
    (
        SELECT
            COUNT(CASE WHEN t.Status = N'Completed' THEN 1 END) AS CompletedTasks,
            COUNT(*) AS TotalTasks
        FROM dbo.[Task] AS t
        WHERE t.ProjectId = p.ProjectId
    ) AS taskCounts
    ORDER BY p.ProjectId ASC;
    SELECT
    pu.ProjectsProjectId AS ProjectId,
    CONCAT(u.FirstName, ' ', u.LastName) AS EmployeeName,
    u.ProfilePicture
FROM dbo.ProjectsUser AS pu
JOIN dbo.[User] AS u ON u.UserId = pu.UsersUserId
WHERE u.ProfilePicture <> N''
ORDER BY ProjectId, u.UserId;
END;
GO

CREATE   PROCEDURE dbo.GetProjectTeamOptions
    @ProjectId int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        u.UserId,
        LTRIM(RTRIM(CONCAT(u.FirstName, N' ', u.LastName))) AS EmployeeName,
        CONVERT(bit, CASE WHEN pu.UsersUserId IS NULL THEN 0 ELSE 1 END) AS IsSelected
    FROM dbo.[User] AS u
    LEFT JOIN dbo.ProjectsUser AS pu
        ON pu.UsersUserId = u.UserId
       AND pu.ProjectsProjectId = @ProjectId
    ORDER BY u.FirstName, u.LastName, u.UserId;
END;
GO

CREATE   PROC GetPromotionById
@PromotionId INT
AS
BEGIN
    SELECT * FROM Promotion
    WHERE PromotionId = @PromotionId
END
GO

CREATE   PROC GetPromotions
AS
BEGIN
    SELECT
        Promotion.PromotionId,
        [User].FirstName + ' ' + [User].LastName AS EmployeeName,
        [User].ProfilePicture AS ProfilePicture,
        Promotion.DesignationFrom,
        Promotion.DesignationTo,
        Promotion.Date
    FROM Promotion
    INNER JOIN [User] ON Promotion.UserID = [User].UserId
END
GO

CREATE   PROC GetResignationById
@ResignationId INT
AS
BEGIN
    SELECT *
    FROM Resignation
    WHERE ResignationId = @ResignationId
END
GO

CREATE   PROC GetResignationEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS FullName, DepartmentId
    FROM [User]
END
GO

CREATE   PROC GetResignations
AS
BEGIN
    SELECT r.ResignationId,r.UserID,r.DepartmentId,u.FirstName + ' ' + u.LastName AS EmployeeName,u.ProfilePicture,d.Name AS DepartmentName,
    r.Reason,r.NoticeDate,r.ResignDate
    FROM Resignation r
    INNER JOIN [User] u ON r.UserID = u.UserId
    INNER JOIN Departments d ON r.DepartmentId = d.DepartmentId
END
GO

CREATE   PROCEDURE dbo.GetTasks
AS
BEGIN

    SELECT
        t.TaskId,
        p.ProjectName,
        t.ProjectId,
        t.Title,
        t.Priority,
        t.Status,
        t.Deadline,
        COALESCE(latest.Percentage, 0) AS Percentage,
        COALESCE(latest.DueDate, t.Deadline) AS BoardDueDate
    FROM dbo.Task AS t
    INNER JOIN dbo.AllProjects AS p
        ON p.ProjectId = t.ProjectId
    OUTER APPLY
    (
        SELECT TOP (1)
            tb.Percentage,
            tb.DueDate
        FROM dbo.TaskBoards AS tb
        WHERE tb.ProjectId = t.ProjectId
          AND tb.TaskId = t.TaskId
        ORDER BY tb.TaskBoardId DESC
    ) AS latest;
END;
GO

CREATE   PROC GetTerminationById
    @TerminationId INT
AS
BEGIN
    SELECT TerminationId, UserID, TerminationType, NoticeDate, ResignDate, Reason
    FROM Termination
    WHERE TerminationId = @TerminationId
END
GO

CREATE   PROC GetTerminations
AS
BEGIN
    SELECT t.TerminationId,
           t.UserID,
           u.FirstName + ' ' + u.LastName AS EmployeeName,
           u.ProfilePicture,
           t.TerminationType,
           t.NoticeDate,
           t.ResignDate,
           t.Reason
    FROM Termination t
    INNER JOIN [User] u ON t.UserID = u.UserId
    ORDER BY t.TerminationId
END
GO

CREATE   PROC GetTicketAttachments
    @TicketId INT
AS
BEGIN
    SELECT AttachmentId, FileName, FilePath, UploadedDate
    FROM TicketAttachment
    WHERE TicketId = @TicketId
END
GO

CREATE   PROC GetTicketById
    @TicketId INT
AS
BEGIN
    SELECT t.TicketId, t.TicketNo, t.TicketTitle,
           CAST(t.EventCategory AS NVARCHAR(100)) AS EventCategory,
           t.Subject, t.TicketDescription, t.Priority, t.Status, t.Visibility,
           t.RaisedBy, t.AssignedTo, t.AssignedBy,
           t.CreatedAt, t.AssignedDate, t.StartedDate, t.ResolvedDate, t.ClosedDate,
           r.FirstName + ' ' + r.LastName AS RaisedByName,
           a.FirstName + ' ' + a.LastName AS AssignedToName,
           m.FirstName + ' ' + m.LastName AS AssignedByName,
           (SELECT COUNT(*) FROM TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM Tickets t
    LEFT JOIN [User] r ON t.RaisedBy = r.UserId
    LEFT JOIN [User] a ON t.AssignedTo = a.UserId
    LEFT JOIN [User] m ON t.AssignedBy = m.UserId
    WHERE t.TicketId = @TicketId
END
GO

CREATE   PROC GetTicketCategories
AS
BEGIN
    SELECT c.CategoryId, c.CategoryName,
           (SELECT COUNT(*) FROM Tickets t
            WHERE CAST(t.EventCategory AS NVARCHAR(100)) = c.CategoryName) AS TicketCount
    FROM TicketCategory c
    ORDER BY c.CategoryName
END
GO

CREATE   PROC GetTicketEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS EmployeeName
    FROM [User]
    ORDER BY FirstName
END
GO

CREATE   PROC GetTicketHistory
    @TicketId INT
AS
BEGIN
    SELECT h.OldStatus, h.NewStatus, h.ChangedDate, h.Remarks,
           u.FirstName + ' ' + u.LastName AS ChangedByName
    FROM TicketHistory h
    LEFT JOIN [User] u ON h.ChangedBy = u.UserId
    WHERE h.TicketId = @TicketId
    ORDER BY h.ChangedDate, h.HistoryId
END
GO

CREATE   PROC GetTicketReplies
    @TicketId INT
AS
BEGIN
    SELECT ReplyId, ReplyMessage, RepliedBy, RepliedAt
    FROM TicketReplies
    WHERE TicketId = @TicketId
    ORDER BY RepliedAt
END
GO

CREATE   PROC GetTicketResolution
    @TicketId INT
AS
BEGIN
    SELECT TOP 1 x.Solution, x.ResolutionNotes, x.ResolvedDate,
           u.FirstName + ' ' + u.LastName AS ResolvedByName
    FROM TicketResolution x
    INNER JOIN [User] u ON x.ResolvedBy = u.UserId
    WHERE x.TicketId = @TicketId
    ORDER BY x.ResolvedDate DESC
END
GO

CREATE   PROC GetTickets
    @Mode NVARCHAR(20),
    @UserId INT
AS
BEGIN
    SELECT t.TicketId, t.TicketNo, t.TicketTitle,
           CAST(t.EventCategory AS NVARCHAR(100)) AS EventCategory,
           t.Subject, t.TicketDescription, t.Priority, t.Status, t.CreatedAt,
           r.FirstName + ' ' + r.LastName AS RaisedByName,
           a.FirstName + ' ' + a.LastName AS AssignedToName,
           m.FirstName + ' ' + m.LastName AS AssignedByName,
           (SELECT COUNT(*) FROM TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM Tickets t
    LEFT JOIN [User] r ON t.RaisedBy = r.UserId
    LEFT JOIN [User] a ON t.AssignedTo = a.UserId
    LEFT JOIN [User] m ON t.AssignedBy = m.UserId
    WHERE (@Mode = 'All')
       OR (@Mode = 'Raised' AND t.RaisedBy = @UserId)
       OR (@Mode = 'Assigned' AND t.AssignedTo = @UserId)
       OR (@Mode = 'Pending' AND t.Status = 'Open')
    ORDER BY t.CreatedAt DESC
END
GO

CREATE   PROC GetTodaysPromotions
AS
BEGIN
    SELECT p.UserID,u.FirstName + ' ' + u.LastName AS EmployeeName,u.Email,p.DesignationTo,p.Date
    FROM Promotion p INNER JOIN [User] u ON p.UserID = u.UserId
    WHERE CAST(p.Date AS DATE) = CAST(GETDATE() AS DATE);
END
GO

CREATE   PROCEDURE dbo.Hrms_AddDepartment
    @name nvarchar(150), @createdBy nvarchar(256)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Departments WITH (UPDLOCK) WHERE Name = @name)
    BEGIN
        SELECT 0;
        RETURN;
    END;
    INSERT dbo.Departments (Name, NoOfEmployee, Status, CreatedAt, CreatedBy)
    VALUES (@name, 0, 'Active', SYSDATETIME(), @createdBy);
    SELECT 1;
END;
GO

CREATE   PROCEDURE dbo.Hrms_AddProject
    @name nvarchar(150), @client nvarchar(150), @description nvarchar(1000), @start date, @deadline date
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.AllProjects
    (ProjectName,ClientName,Description,StartDate,EndDate,Priority,ProjectValue,PriceType,FilePath,LogoPath,Status,ManagerName)
    VALUES (@name,@client,@description,@start,@deadline,'Medium',0,'','','','Active','')
END;
GO

CREATE   PROCEDURE dbo.Hrms_AdminDashboardItems
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    IF @role <> 'Admin'
        RETURN;

    DECLARE @today date = CONVERT(date, SYSDATETIME());
    DECLARE @tomorrow date = DATEADD(day, 1, @today);

    SELECT 'Schedules' AS Category, e.Title, e.ItemDate
    FROM (
        SELECT TOP (5) Title, TRY_CONVERT(date, [Date], 23) AS ItemDate
        FROM dbo.Events
        WHERE Status = 'Active' AND TRY_CONVERT(date, [Date], 23) >= @today
        ORDER BY TRY_CONVERT(date, [Date], 23), Id
    ) e
    UNION ALL
    SELECT 'Recent Activities', a.Title, a.CreatedDate
    FROM (
        SELECT TOP (5) Title, CreatedDate FROM dbo.Activiti
        WHERE CreatedDate IS NOT NULL ORDER BY CreatedDate DESC, ActivityId DESC
    ) a
    UNION ALL
    SELECT 'Birthdays', CONCAT(FirstName, ' ', LastName),
        CASE WHEN MONTH(DateOfBirth) = MONTH(@today) AND DAY(DateOfBirth) = DAY(@today) THEN @today ELSE @tomorrow END
    FROM dbo.[User] WHERE Status = 'Active' AND (
        (MONTH(DateOfBirth) = MONTH(@today) AND DAY(DateOfBirth) = DAY(@today))
        OR (MONTH(DateOfBirth) = MONTH(@tomorrow) AND DAY(DateOfBirth) = DAY(@tomorrow))
    );
END;
GO

CREATE   PROCEDURE dbo.Hrms_AdminDashboardSummary
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    IF @role <> 'Admin'
        RETURN;

    SELECT a.Records, a.Present, a.Absent, a.ProductionHours, a.OvertimeHours, a.BreakHours, a.WorkingHours,
        p.Projects, p.Clients, t.Tasks, t.Completed, t.OnHold, t.InProgress, t.Pending, u.NewHires
    FROM (
        SELECT COUNT(*) AS Records, COUNT(CASE WHEN Status = 'Present' THEN 1 END) AS Present,
            COUNT(CASE WHEN Status = 'Absent' THEN 1 END) AS Absent,
            COALESCE(SUM(ProductionHours), 0) AS ProductionHours, COALESCE(SUM(OvertimeHours), 0) AS OvertimeHours,
            COALESCE(SUM(BreakHours), 0) AS BreakHours, COALESCE(SUM(WorkingHours), 0) AS WorkingHours
        FROM dbo.Attendance WHERE [Date] >= @start AND [Date] < @end
    ) a
    CROSS JOIN (
        SELECT COUNT(*) AS Projects, COUNT(DISTINCT NULLIF(LTRIM(RTRIM(ClientName)), '')) AS Clients FROM dbo.AllProjects
    ) p
    CROSS JOIN (
        SELECT COUNT(*) AS Tasks, COUNT(CASE WHEN Status = 'Completed' THEN 1 END) AS Completed,
            COUNT(CASE WHEN Status IN ('Onhold', 'On Hold') THEN 1 END) AS OnHold,
            COUNT(CASE WHEN Status IN ('Inprogress', 'In Progress') THEN 1 END) AS InProgress,
            COUNT(CASE WHEN Status = 'Pending' THEN 1 END) AS Pending
        FROM dbo.Task
    ) t
    CROSS JOIN (
        SELECT COUNT(*) AS NewHires FROM dbo.[User] WHERE DateOfJoining >= @start AND DateOfJoining < @end
    ) u;
END;
GO

CREATE   PROCEDURE dbo.Hrms_CompleteTask
    @id int, @role nvarchar(20), @department int, @task int
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE t SET Status='Completed' FROM dbo.Task t
                    WHERE t.TaskId=@task AND t.Status<>'Completed' AND
                    (@role='Admin' OR EXISTS (SELECT 1 FROM dbo.Taskmember m JOIN dbo.[User] u ON u.UserId=m.UserId
                    WHERE m.TaskId=t.TaskId AND (@role='Admin' OR u.UserId=@id OR
                (@role='Manager' AND u.DepartmentId=@department))));
    SELECT @@ROWCOUNT;
END;
GO

CREATE   PROCEDURE dbo.Hrms_DecideLeave
    @id int, @role nvarchar(20), @department int, @leave int, @approve bit, @status nvarchar(10), @reviewer nvarchar(256)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @employee int,@type int,@days int;
    SELECT @employee=l.UserId,@type=l.LeaveTypeId,@days=l.NumberOfDays
    FROM dbo.LeaveRequests l WITH (UPDLOCK) JOIN dbo.[User] u ON u.UserId=l.UserId
    WHERE l.LeaveRequestId=@leave AND l.Status='Pending' AND u.UserId<>@id
        AND (@role='Admin' OR (@role='Manager' AND u.DepartmentId=@department));
    IF @employee IS NULL BEGIN SELECT 0; RETURN; END;
    IF @approve=1
    BEGIN
        IF @days<=0 BEGIN SELECT 0; RETURN; END;
        UPDATE dbo.LeaveBalances SET UsedLeaves=UsedLeaves+@days WHERE LeaveBalanceId=(
            SELECT TOP (1) LeaveBalanceId FROM dbo.LeaveBalances WITH (UPDLOCK)
            WHERE UserId=@employee AND LeaveTypeId=@type AND TotalLeaves-UsedLeaves>=@days ORDER BY LeaveBalanceId);
        IF @@ROWCOUNT<>1 BEGIN SELECT 0; RETURN; END;
    END;
    UPDATE dbo.LeaveRequests SET Status=@status,ApprovedBy=@reviewer,
        StatusHistory=CONCAT(StatusHistory,CHAR(10),@status,' on ',CONVERT(nvarchar(19),SYSDATETIME(),120))
        WHERE LeaveRequestId=@leave;
    SELECT 1;
END;
GO

CREATE   PROCEDURE dbo.Hrms_FindIdentity
    @email nvarchar(256), @id int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, CONCAT(u.FirstName, ' ', u.LastName), u.Email, r.RoleName, u.DepartmentId
    FROM dbo.[User] u JOIN dbo.[Role] r ON r.RoleId = u.RoleId
    WHERE u.Status = 'Active' AND r.RoleName IN ('Admin','Manager','Employee','User')
        AND ((@id IS NOT NULL AND u.UserId = @id) OR (@id IS NULL AND u.Email = @email));
END;
GO

CREATE   PROCEDURE dbo.Hrms_FindPasswordHash
    @id int, @email nvarchar(256)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.PasswordHash
    FROM dbo.HrmsPasswordCredentials c
    JOIN dbo.[User] u ON u.UserId = c.UserId AND u.Email = c.Email
    WHERE c.UserId = @id AND c.Email = @email AND u.Status = 'Active';
END;
GO

CREATE   PROCEDURE dbo.Hrms_FindProfile
    @id int, @role nvarchar(20), @department int, @profile int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, CONCAT(u.FirstName,' ',u.LastName),
    u.Email,u.PhoneNumber,COALESCE(d.Name,''),COALESCE(g.Name,''),u.DateOfJoining,u.ProfilePicture
    FROM dbo.[User] u LEFT JOIN dbo.Departments d ON d.DepartmentId=u.DepartmentId
    LEFT JOIN dbo.Designations g ON g.DesignationId=u.DesignationtId WHERE (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department)) AND u.UserId=@profile AND u.Status='Active';
END;
GO

CREATE   PROCEDURE dbo.Hrms_FindProject
    @id int, @role nvarchar(20), @department int, @project int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (100) p.ProjectId,p.ProjectName,p.ManagerName,p.EndDate,p.Status,p.LogoPath
    FROM dbo.AllProjects p WHERE (@role='Admin' OR EXISTS
    (SELECT 1 FROM dbo.ProjectsUser m JOIN dbo.[User] u ON u.UserId=m.UsersUserId
        WHERE m.ProjectsProjectId=p.ProjectId AND (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department)))) AND p.ProjectId=@project;
END;
GO

CREATE   PROCEDURE dbo.Hrms_LeaveBalance
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COALESCE(SUM(TotalLeaves),0),COALESCE(SUM(UsedLeaves),0)
    FROM dbo.LeaveBalances WHERE UserId=@id;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListAttendance
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (100) CONCAT(u.FirstName,' ',u.LastName),
            a.[Date],a.CheckIn,a.CheckOut,a.WorkingHours,a.Status
            FROM dbo.Attendance a JOIN dbo.[User] u ON u.UserId=a.UserId
            WHERE a.[Date]>=@start AND a.[Date]<@end AND (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department)) ORDER BY a.[Date] DESC,a.AttendanceId DESC;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListDepartments
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Name, Status FROM dbo.Departments ORDER BY Name;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListLeave
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (100) l.LeaveRequestId,l.UserId,
            CONCAT(u.FirstName,' ',u.LastName),t.LeaveType,l.StartDate,l.EndDate,l.NumberOfDays,l.Status
            FROM dbo.LeaveRequests l JOIN dbo.[User] u ON u.UserId=l.UserId
            JOIN dbo.MasterLeaveTypes t ON t.LeaveTypeId=l.LeaveTypeId
            WHERE l.StartDate<@end AND l.EndDate>=@start AND (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department)) ORDER BY l.StartDate DESC,l.LeaveRequestId DESC;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListLeaveTypes
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DISTINCT t.LeaveTypeId,t.LeaveType
    FROM dbo.MasterLeaveTypes t JOIN dbo.LeaveBalances b ON b.LeaveTypeId=t.LeaveTypeId
    WHERE b.UserId=@id ORDER BY t.LeaveType;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListPeople
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, CONCAT(u.FirstName,' ',u.LastName),
    u.Email,u.PhoneNumber,COALESCE(d.Name,''),COALESCE(g.Name,''),u.DateOfJoining,u.ProfilePicture
    FROM dbo.[User] u LEFT JOIN dbo.Departments d ON d.DepartmentId=u.DepartmentId
    LEFT JOIN dbo.Designations g ON g.DesignationId=u.DesignationtId WHERE (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department)) AND u.Status='Active' ORDER BY u.FirstName,u.LastName;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListProjects
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (100) p.ProjectId,p.ProjectName,p.ManagerName,p.EndDate,p.Status,p.LogoPath
    FROM dbo.AllProjects p WHERE (@role='Admin' OR EXISTS
    (SELECT 1 FROM dbo.ProjectsUser m JOIN dbo.[User] u ON u.UserId=m.UsersUserId
        WHERE m.ProjectsProjectId=p.ProjectId AND (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department)))) ORDER BY p.EndDate,p.ProjectId;
END;
GO

CREATE   PROCEDURE dbo.Hrms_ListTasks
    @id int, @role nvarchar(20), @department int, @start date, @end date
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (100) t.TaskId,t.Title,p.ProjectName,t.Deadline,t.Status
            FROM dbo.Task t JOIN dbo.AllProjects p ON p.ProjectId=t.ProjectId
            WHERE @role='Admin' OR EXISTS (SELECT 1 FROM dbo.Taskmember m JOIN dbo.[User] u ON u.UserId=m.UserId
              WHERE m.TaskId=t.TaskId AND (@role='Admin' OR u.UserId=@id OR
    (@role='Manager' AND u.DepartmentId=@department))) ORDER BY t.Deadline,t.TaskId;
END;
GO

CREATE   PROCEDURE dbo.Hrms_LoadBrand
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (1) OrganizationName, OrganizationLogo
    FROM dbo.Organization ORDER BY OrganizationId DESC;
END;
GO

CREATE   PROCEDURE dbo.Hrms_RecordAttendance
    @id int, @today date, @now datetime2, @out bit
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @attendance int;
    SELECT TOP (1) @attendance=AttendanceId FROM dbo.Attendance WITH (UPDLOCK)
        WHERE UserId=@id AND [Date]>=@today AND [Date]<DATEADD(day,1,@today) ORDER BY AttendanceId DESC;
    IF @out=1
        UPDATE dbo.Attendance SET CheckOut=@now,
            WorkingHours=DATEDIFF(second,CheckIn,@now)/3600.0,
            ProductionHours=CASE WHEN DATEDIFF(second,CheckIn,@now)/3600.0>BreakHours
                THEN DATEDIFF(second,CheckIn,@now)/3600.0-BreakHours ELSE 0 END
        WHERE AttendanceId=@attendance AND CheckOut IS NULL AND CheckIn<=@now;
    ELSE IF @attendance IS NULL
        INSERT dbo.Attendance (UserId,[Date],CheckIn,WorkingHours,ProductionHours,OvertimeHours,BreakHours,Late,Status)
        VALUES (@id,@today,@now,0,0,0,0,0,'Present');
    ELSE
        UPDATE dbo.Attendance SET CheckIn=@now,Status='Present'
        WHERE AttendanceId=@attendance AND CheckIn IS NULL AND CheckOut IS NULL;
    SELECT @@ROWCOUNT;
END;
GO

CREATE   PROCEDURE dbo.Hrms_RequestLeave
    @id int, @type int, @from date, @to date, @reason nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @days int=DATEDIFF(day,@from,@to)+1;
    SELECT @days=@days-COUNT(DISTINCT TRY_CONVERT(date,e.Date))
    FROM dbo.Events e JOIN dbo.EventTypes t ON t.Id=e.EventTypeId
    WHERE e.Status='Active' AND t.Name='Holiday' AND TRY_CONVERT(date,e.Date) BETWEEN @from AND @to;
    IF @days>0 AND EXISTS (SELECT 1 FROM dbo.LeaveBalances WHERE UserId=@id
        AND LeaveTypeId=@type AND TotalLeaves-UsedLeaves>=@days)
        AND NOT EXISTS (SELECT 1 FROM dbo.LeaveRequests WHERE UserId=@id
            AND Status IN ('Pending','Approved') AND StartDate<=@to AND EndDate>=@from)
    BEGIN
        INSERT dbo.LeaveRequests (UserId,LeaveTypeId,StartDate,EndDate,NumberOfDays,Reason,ApprovedBy,Status,StatusHistory)
        VALUES (@id,@type,@from,@to,@days,@reason,'','Pending','Submitted');
        SELECT 1;
    END
    ELSE SELECT 0;
END;
GO

CREATE   PROCEDURE dbo.Hrms_UpgradePassword
    @id int, @hash nvarchar(max), @old nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HrmsPasswordCredentials SET PasswordHash=@hash
    WHERE UserId=@id AND @hash LIKE 'pbkdf2-sha256:%'
        AND CONVERT(varbinary(max),PasswordHash)=CONVERT(varbinary(max),@old);
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_fetchevents
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.Eventid, e.Eventypeid, e.Eventtitle, CONVERT(char(10), e.[date], 23) AS [date], e.[status], t.Eventcolor
    FROM dbo.HrmsFm_Events e
    JOIN dbo.HrmsFm_Eventtype t ON t.Eventypeid = e.Eventypeid ORDER BY e.[date], e.Eventid;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_fetcheventtype
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Eventypeid, Eventtypename, Eventcolor FROM dbo.HrmsFm_Eventtype ORDER BY Eventtypename;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_fetchtrainingtype
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.HrmsFm_TrainingType ORDER BY TrainingType;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_GetTrainer
    @TrainerId int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.HrmsFm_Trainer WHERE TrainerId = @TrainerId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_GetTraining
    @Trainingid int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Trainingid, TrainerId, Trainingtypeid, Roleid, Trainingcost, Description, [status],
           CONVERT(char(10), startdate, 23) AS startdate, CONVERT(char(10), enddate, 23) AS enddate
    FROM dbo.HrmsFm_Training WHERE Trainingid = @Trainingid;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_addevents
    @Eventtitle varchar(100), @date date, @Eventypeid int, @status varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Events(Eventtitle, [date], Eventypeid, [status]) VALUES (@Eventtitle, @date, @Eventypeid, @status);
    SELECT 'Event added.';
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_AddTrainer
    @FirstName varchar(100), @LastName varchar(100), @Email varchar(100), @Description varchar(100),
    @Status varchar(100), @Phone varchar(100), @Profile varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Trainer(FirstName, LastName, Email, Description, [Status], Phone, [Profile])
    VALUES (@FirstName, @LastName, @Email, @Description, @Status, @Phone, @Profile);
    SELECT 'Trainer added.';
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_addTraining
    @TrainerId int, @Trainingtypeid int, @Roleid int, @Trainingcost decimal(9,2),
    @Description varchar(100), @status varchar(100), @startdate date, @enddate date
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Training(TrainerId, Trainingtypeid, Roleid, Trainingcost, Description, [status], startdate, enddate)
    VALUES (@TrainerId, @Trainingtypeid, @Roleid, @Trainingcost, @Description, @status, @startdate, @enddate);
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_AddTriningtype
    @TrainingType varchar(100), @Description varchar(100), @status varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_TrainingType(TrainingType, Description, [status]) VALUES (@TrainingType, @Description, @status);
    SELECT 'Training type added.';
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_deleteadmindocument
    @DocumentId int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_Admindocuments OUTPUT deleted.FilePath WHERE DocumentId = @DocumentId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_DeleteEmployeeDocument
    @DocumentId int, @UserId int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_EmployeeDocuments OUTPUT deleted.FilePath
    WHERE DocumentId = @DocumentId AND UserId = @UserId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_DeleteEvent
    @Eventid int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_Events WHERE Eventid = @Eventid;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_deleteeventtype
    @Eventypeid int
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.HrmsFm_Events WHERE Eventypeid = @Eventypeid)
        SELECT 'This event type is in use.';
    ELSE
    BEGIN
        DELETE dbo.HrmsFm_Eventtype WHERE Eventypeid = @Eventypeid;
        SELECT 'Event type deleted.';
    END
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_deletetrainer
    @TrainerId int
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.HrmsFm_Training WHERE TrainerId = @TrainerId)
        SELECT 'Trainer is assigned to training.';
    ELSE
    BEGIN
        DELETE dbo.HrmsFm_Trainer WHERE TrainerId = @TrainerId;
        SELECT 'Trainer deleted.';
    END
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_deletetraining
    @Trainingid int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_Training WHERE Trainingid = @Trainingid;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_deletetrainingtype
    @Trainingtypeid int
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.HrmsFm_Training WHERE Trainingtypeid = @Trainingtypeid)
        SELECT 'Training type is assigned to training.';
    ELSE
    BEGIN
        DELETE dbo.HrmsFm_TrainingType WHERE Trainingtypeid = @Trainingtypeid;
        SELECT 'Training type deleted.';
    END
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_Eventtype
    @Eventtypename varchar(100), @Eventcolor varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Eventtype(Eventtypename, Eventcolor) VALUES (@Eventtypename, @Eventcolor);
    SELECT 'Event type added.';
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_fetchadmindocuments
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DocumentId, d.DocumentType, d.UserId, u.Email, d.FilePath
    FROM dbo.HrmsFm_Admindocuments d JOIN dbo.[User] u ON u.UserId = d.UserId
    ORDER BY d.DocumentId DESC;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_fetchemployeedocuments
    @UserId int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.HrmsFm_sp_GetEmployeeDocuments @UserId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_FetchEventById
    @Eventid int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.Eventid, e.Eventypeid, e.Eventtitle, CONVERT(char(10), e.[date], 23) AS [date], e.[status], t.Eventcolor
    FROM dbo.HrmsFm_Events e
    JOIN dbo.HrmsFm_Eventtype t ON t.Eventypeid = e.Eventypeid WHERE e.Eventid = @Eventid;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_fetchrole
AS
BEGIN
    SET NOCOUNT ON;
    SELECT RoleId, RoleName FROM dbo.[Role] ORDER BY RoleName;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_FetchTrainer
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.HrmsFm_Trainer ORDER BY FirstName, LastName;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_fetchtraining
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Trainingid, tr.FirstName, tt.TrainingType, r.RoleName, t.Trainingcost, t.Description, t.[Status],
           CONVERT(char(10), t.startdate, 23) AS Startdate, CONVERT(char(10), t.enddate, 23) AS Enddate
    FROM dbo.HrmsFm_Training t
    JOIN dbo.HrmsFm_Trainer tr ON tr.TrainerId = t.TrainerId
    JOIN dbo.HrmsFm_TrainingType tt ON tt.Trainingtypeid = t.Trainingtypeid
    JOIN dbo.[Role] r ON r.RoleId = t.Roleid
    ORDER BY t.startdate DESC, t.Trainingid DESC;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_GetEmployeeDocuments
    @UserId int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DocumentId, UserId, DocumentName, FilePath FROM dbo.HrmsFm_EmployeeDocuments
    WHERE UserId = @UserId ORDER BY DocumentId DESC;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_getusers
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, Email FROM dbo.[User] WHERE [Status] = 'Active' ORDER BY Email;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_saveadmindocument
    @UserId int, @DocumentType varchar(100), @FilePath varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Admindocuments(UserId, DocumentType, FilePath) VALUES (@UserId, @DocumentType, @FilePath);
    SELECT 'Document uploaded.';
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_sp_SaveEmployeeDocument
    @UserId int, @DocumentName varchar(200), @FilePath varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_EmployeeDocuments(UserId, DocumentName, FilePath) VALUES (@UserId, @DocumentName, @FilePath);
    SELECT 'Document uploaded.';
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_UpdateTrainer
    @TrainerId int, @FirstName varchar(100), @LastName varchar(100), @Email varchar(100), @Description varchar(100),
    @Status varchar(100), @Phone varchar(100), @Profile varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HrmsFm_Trainer SET FirstName = @FirstName, LastName = @LastName, Email = @Email,
        Description = @Description, [Status] = @Status, Phone = @Phone, [Profile] = @Profile
    WHERE TrainerId = @TrainerId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFm_UpdateTraining
    @Trainingid int, @TrainerId int, @Trainingtypeid int, @Roleid int, @Trainingcost decimal(9,2),
    @Description varchar(100), @status varchar(100), @startdate date, @enddate date
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HrmsFm_Training SET TrainerId = @TrainerId, Trainingtypeid = @Trainingtypeid,
        Roleid = @Roleid, Trainingcost = @Trainingcost, Description = @Description,
        [status] = @status, startdate = @startdate, enddate = @enddate
    WHERE Trainingid = @Trainingid;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_AddTicketReply
    @ActorId int, @TicketId int, @Message nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Tickets WHERE TicketId = @TicketId AND [Status] <> 'Closed')
        THROW 51002, 'Ticket is closed.', 1;
    INSERT dbo.TicketReplies(TicketId,ReplyMessage,RepliedBy,RepliedAt)
    SELECT @TicketId,@Message,LEFT(CONCAT(FirstName,' ',LastName),100),SYSDATETIME()
    FROM dbo.[User] WHERE UserId = @ActorId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_AssignTicket
    @ActorId int, @TicketId int, @AssignedTo int, @Comment nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    IF NOT EXISTS (
        SELECT 1 FROM dbo.[User] u JOIN dbo.[User] actor ON actor.UserId = @ActorId
        JOIN dbo.[Role] r ON r.RoleId = u.RoleId
        WHERE u.UserId = @AssignedTo AND u.[Status] = 'Active'
          AND (dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin' OR
               (dbo.HrmsFs_TicketActorRole(@ActorId) = 'Manager' AND u.DepartmentId = actor.DepartmentId AND r.RoleName IN ('Employee','User')))
    ) THROW 51001, 'Ticket assignee unavailable.', 1;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    DECLARE @OldStatus nvarchar(100);
    SELECT @OldStatus = [Status] FROM dbo.Tickets WITH (UPDLOCK, HOLDLOCK)
    WHERE TicketId = @TicketId AND (1 = 1);
    IF @OldStatus IS NULL OR @OldStatus NOT IN ('Open','Reopened')
        THROW 51002, 'This ticket action is not available.', 1;
    UPDATE dbo.Tickets SET AssignedTo = @AssignedTo, AssignedBy = @ActorId, AssignedDate = SYSDATETIME(), [Status] = 'Assigned' WHERE TicketId = @TicketId;
    IF @Comment <> ''
        INSERT dbo.TicketReplies(TicketId,ReplyMessage,RepliedBy,RepliedAt)
        SELECT @TicketId,@Comment,LEFT(CONCAT(FirstName,' ',LastName),100),SYSDATETIME() FROM dbo.[User] WHERE UserId = @ActorId;
    INSERT dbo.TicketHistory(TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Assigned', @ActorId, @Comment);
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_CloseTicket
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    DECLARE @OldStatus nvarchar(100);
    SELECT @OldStatus = [Status] FROM dbo.Tickets WITH (UPDLOCK, HOLDLOCK)
    WHERE TicketId = @TicketId AND (RaisedBy = @ActorId OR dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin');
    IF @OldStatus IS NULL OR @OldStatus NOT IN ('Resolved')
        THROW 51002, 'This ticket action is not available.', 1;
    UPDATE dbo.Tickets SET [Status] = 'Closed', ClosedDate = SYSDATETIME() WHERE TicketId = @TicketId;
    INSERT dbo.TicketHistory(TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Closed', @ActorId, 'Solution accepted');
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_DeletePromotion
    @PromotionId INT
AS
BEGIN
    DELETE FROM dbo.Promotion
    WHERE PromotionId = @PromotionId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_DeleteResignation
@ResignationId INT
AS
BEGIN
    DELETE FROM dbo.Resignation
    WHERE ResignationId = @ResignationId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_DeleteTermination
    @TerminationId INT
AS
BEGIN
    DELETE FROM dbo.Termination
    WHERE TerminationId = @TerminationId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetAssignableEmployees
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    SELECT u.UserId, CONCAT(u.FirstName, ' ', u.LastName) AS EmployeeName
    FROM dbo.[User] u
    JOIN dbo.[User] actor ON actor.UserId = @ActorId
    JOIN dbo.[Role] r ON r.RoleId = u.RoleId
    WHERE u.[Status] = 'Active'
      AND (dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin' OR
           (dbo.HrmsFs_TicketActorRole(@ActorId) = 'Manager' AND u.DepartmentId = actor.DepartmentId AND r.RoleName IN ('Employee', 'User')))
    ORDER BY u.FirstName, u.LastName;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetDesignations
AS

BEGIN
    SELECT DesignationId, Name
    FROM dbo.Designations
END;
GO

-- Install in the working Pulse360 database after restoring its schema.

CREATE   PROCEDURE dbo.HrmsFs_GetEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS FullName
    FROM dbo.[User]
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetPromotionById @PromotionId int
AS
SELECT PromotionId, UserID, DesignationFrom, DesignationTo, [Date]
FROM dbo.Promotion WHERE PromotionId = @PromotionId;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetPromotions
AS
BEGIN
    SELECT
        Promotion.PromotionId, Promotion.UserID,
        [User].FirstName + ' ' + [User].LastName AS EmployeeName,
        [User].ProfilePicture AS ProfilePicture,
        Promotion.DesignationFrom,
        Promotion.DesignationTo,
        Promotion.Date
    FROM dbo.Promotion
    INNER JOIN dbo.[User]
        ON Promotion.UserID = [User].UserId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetResignationById
@ResignationId INT
AS
BEGIN
    SELECT *
    FROM dbo.Resignation
    WHERE ResignationId = @ResignationId
END;
GO

-- Install in the working Pulse360 database after restoring its schema.

CREATE   PROCEDURE dbo.HrmsFs_GetResignationEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS FullName, DepartmentId
    FROM dbo.[User]
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetResignations
AS
BEGIN
    SELECT r.ResignationId,r.UserID,r.DepartmentId,u.FirstName + ' ' + u.LastName AS EmployeeName,u.ProfilePicture,d.Name AS DepartmentName,
    r.Reason,r.NoticeDate,r.ResignDate
    FROM dbo.Resignation r
    INNER JOIN dbo.[User] u ON r.UserID = u.UserId
    INNER JOIN dbo.Departments d ON r.DepartmentId = d.DepartmentId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTerminationById
    @TerminationId INT
AS
BEGIN
    SELECT TerminationId, UserID, TerminationType, NoticeDate, ResignDate, Reason
    FROM dbo.Termination
    WHERE TerminationId = @TerminationId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTerminationEmployees
AS
SELECT UserId, CONCAT(FirstName, ' ', LastName) AS FullName
FROM dbo.[User] ORDER BY FirstName, LastName;
GO

-- Install in the working Pulse360 database after restoring its schema.

CREATE   PROCEDURE dbo.HrmsFs_GetTerminations
AS
BEGIN
    SELECT t.TerminationId,
           t.UserID,
           u.FirstName + ' ' + u.LastName AS EmployeeName,
           u.ProfilePicture,
           t.TerminationType,
           t.NoticeDate,
           t.ResignDate,
           t.Reason
    FROM dbo.Termination t
    INNER JOIN dbo.[User] u ON t.UserID = u.UserId
    ORDER BY t.TerminationId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTicketAttachments
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    SELECT AttachmentId,FileName,FilePath,UploadedDate FROM dbo.TicketAttachment WHERE TicketId = @TicketId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTicketById
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.*, COALESCE(r.FirstName + ' ' + r.LastName, '-') AS RaisedByName,
           COALESCE(a.FirstName + ' ' + a.LastName, 'Not assigned') AS AssignedToName,
           COALESCE(m.FirstName + ' ' + m.LastName, '-') AS AssignedByName,
           (SELECT COUNT(*) FROM dbo.TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM dbo.Tickets t
    LEFT JOIN dbo.[User] r ON r.UserId = t.RaisedBy
    LEFT JOIN dbo.[User] a ON a.UserId = t.AssignedTo
    LEFT JOIN dbo.[User] m ON m.UserId = t.AssignedBy
    WHERE dbo.HrmsFs_CanReadTicket(@ActorId, t.TicketId) = 1
      AND t.TicketId = @TicketId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTicketEmployees
    @ActorId int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, CONCAT(FirstName, ' ', LastName) AS EmployeeName
    FROM dbo.[User] WHERE [Status] = 'Active' AND dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin'
    ORDER BY FirstName, LastName;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTicketHistory
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    SELECT x.OldStatus,x.NewStatus,x.ChangedDate,x.Remarks,CONCAT(u.FirstName,' ',u.LastName) AS ChangedByName
    FROM dbo.TicketHistory x LEFT JOIN dbo.[User] u ON u.UserId = x.ChangedBy
    WHERE x.TicketId = @TicketId ORDER BY x.ChangedDate,x.HistoryId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTicketReplies
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    SELECT ReplyId,ReplyMessage,RepliedBy,RepliedAt FROM dbo.TicketReplies WHERE TicketId = @TicketId ORDER BY RepliedAt, ReplyId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTicketResolution
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    SELECT TOP (1) x.Solution,x.ResolutionNotes,x.ResolvedDate,CONCAT(u.FirstName,' ',u.LastName) AS ResolvedByName
    FROM dbo.TicketResolution x JOIN dbo.[User] u ON u.UserId = x.ResolvedBy
    WHERE x.TicketId = @TicketId ORDER BY x.ResolvedDate DESC;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_GetTickets
    @ActorId int, @Mode nvarchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.*, COALESCE(r.FirstName + ' ' + r.LastName, '-') AS RaisedByName,
           COALESCE(a.FirstName + ' ' + a.LastName, 'Not assigned') AS AssignedToName,
           COALESCE(m.FirstName + ' ' + m.LastName, '-') AS AssignedByName,
           (SELECT COUNT(*) FROM dbo.TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM dbo.Tickets t
    LEFT JOIN dbo.[User] r ON r.UserId = t.RaisedBy
    LEFT JOIN dbo.[User] a ON a.UserId = t.AssignedTo
    LEFT JOIN dbo.[User] m ON m.UserId = t.AssignedBy
    WHERE dbo.HrmsFs_CanReadTicket(@ActorId, t.TicketId) = 1
      AND ((@Mode = 'All' AND dbo.HrmsFs_TicketActorRole(@ActorId) IN ('Admin','Manager'))
           OR (@Mode = 'Raised' AND t.RaisedBy = @ActorId)
           OR (@Mode = 'Assigned' AND t.AssignedTo = @ActorId))
    ORDER BY t.CreatedAt DESC, t.TicketId DESC;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_InsertPromotion
    @UserID int, @DesignationFrom nvarchar(100), @DesignationTo nvarchar(100), @Date datetime2
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    INSERT dbo.Promotion(UserID, DesignationFrom, DesignationTo, [Date])
    VALUES (@UserID, @DesignationFrom, @DesignationTo, @Date);

    IF CONVERT(date, @Date) = CONVERT(date, SYSDATETIME())
    BEGIN
        UPDATE u SET DesignationtId = d.DesignationId
        FROM dbo.[User] u
        CROSS APPLY
        (
            SELECT MIN(DesignationId) AS DesignationId
            FROM dbo.Designations
            WHERE DepartmentId = u.DepartmentId AND Name = @DesignationTo
            HAVING COUNT(*) = 1
        ) d
        WHERE u.UserId = @UserID;
        IF @@ROWCOUNT = 0
            THROW 51003, 'Select a designation in the employee department.', 1;
    END

    COMMIT TRANSACTION;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_InsertResignation
    @UserID INT,
    @DepartmentId INT,
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(500)
AS
BEGIN
    INSERT INTO dbo.Resignation(UserID,DepartmentId,NoticeDate,ResignDate,Reason)
    VALUES(@UserID,@DepartmentId,@NoticeDate,@ResignDate,@Reason)
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_InsertTermination
    @UserID INT,
    @TerminationType NVARCHAR(100),
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO dbo.Termination (UserID, TerminationType, NoticeDate, ResignDate, Reason)
    VALUES (@UserID, @TerminationType, @NoticeDate, @ResignDate, @Reason)
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_InsertTicket
    @ActorId int, @Subject nvarchar(200), @Description nvarchar(max), @Priority nvarchar(20), @RaisedBy int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_TicketActorRole(@ActorId) IS NULL
       OR (@RaisedBy <> @ActorId AND NOT (dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin'))
       OR NOT EXISTS (SELECT 1 FROM dbo.[User] WHERE UserId = @RaisedBy AND [Status] = 'Active')
        THROW 51001, 'Ticket unavailable.', 1;
    INSERT dbo.Tickets(TicketTitle,EventCategory,Subject,TicketDescription,Priority,[Status],Visibility,CreatedAt,RaisedBy)
    VALUES (@Subject,'General',@Subject,@Description,@Priority,'Open','Public',SYSDATETIME(),@RaisedBy);
    DECLARE @NewId int = SCOPE_IDENTITY();
    UPDATE dbo.Tickets SET TicketNo = CONCAT('TKT-', 10000 + @NewId) WHERE TicketId = @NewId;
    INSERT dbo.TicketHistory(TicketId,OldStatus,NewStatus,ChangedBy,Remarks)
    VALUES (@NewId,NULL,'Open',@ActorId,'Ticket raised');
    SELECT @NewId;
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_InsertTicketAttachment
    @ActorId int, @TicketId int, @FileName nvarchar(255), @FilePath nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    INSERT dbo.TicketAttachment(TicketId,FileName,FilePath,UploadedBy,UploadedDate)
    VALUES (@TicketId,@FileName,@FilePath,@ActorId,SYSDATETIME());
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_ReopenTicket
    @ActorId int, @TicketId int, @Remarks nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    DECLARE @OldStatus nvarchar(100);
    SELECT @OldStatus = [Status] FROM dbo.Tickets WITH (UPDLOCK, HOLDLOCK)
    WHERE TicketId = @TicketId AND (RaisedBy = @ActorId OR dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin');
    IF @OldStatus IS NULL OR @OldStatus NOT IN ('Resolved')
        THROW 51002, 'This ticket action is not available.', 1;
    UPDATE dbo.Tickets SET [Status] = 'Reopened', ResolvedDate = NULL WHERE TicketId = @TicketId;
    INSERT dbo.TicketHistory(TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Reopened', @ActorId, @Remarks);
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_ResolveTicket
    @ActorId int, @TicketId int, @Solution nvarchar(max), @Notes nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    DECLARE @OldStatus nvarchar(100);
    SELECT @OldStatus = [Status] FROM dbo.Tickets WITH (UPDLOCK, HOLDLOCK)
    WHERE TicketId = @TicketId AND (AssignedTo = @ActorId OR dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin');
    IF @OldStatus IS NULL OR @OldStatus NOT IN ('In Progress')
        THROW 51002, 'This ticket action is not available.', 1;
    UPDATE dbo.Tickets SET [Status] = 'Resolved', ResolvedDate = SYSDATETIME() WHERE TicketId = @TicketId;
    INSERT dbo.TicketResolution(TicketId,ResolvedBy,Solution,ResolutionNotes,ResolvedDate)
    VALUES (@TicketId,@ActorId,@Solution,@Notes,SYSDATETIME());
    INSERT dbo.TicketHistory(TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Resolved', @ActorId, 'Solution submitted');
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_StartTicketWork
    @ActorId int, @TicketId int
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.HrmsFs_CanReadTicket(@ActorId, @TicketId) = 0
        THROW 51001, 'Ticket unavailable.', 1;
    DECLARE @OldStatus nvarchar(100);
    SELECT @OldStatus = [Status] FROM dbo.Tickets WITH (UPDLOCK, HOLDLOCK)
    WHERE TicketId = @TicketId AND (AssignedTo = @ActorId OR dbo.HrmsFs_TicketActorRole(@ActorId) = 'Admin' OR (dbo.HrmsFs_TicketActorRole(@ActorId) = 'Manager' AND AssignedTo IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.[User] a JOIN dbo.[User] t ON t.UserId = AssignedTo AND a.DepartmentId = t.DepartmentId WHERE a.UserId = @ActorId)));
    IF @OldStatus IS NULL OR @OldStatus NOT IN ('Assigned','Reopened')
        THROW 51002, 'This ticket action is not available.', 1;
    UPDATE dbo.Tickets SET [Status] = 'In Progress', StartedDate = SYSDATETIME() WHERE TicketId = @TicketId;
    INSERT dbo.TicketHistory(TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'In Progress', @ActorId, 'Work started');
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_UpdatePromotion
    @PromotionId INT,
    @UserID INT,
    @DesignationFrom NVARCHAR(100),
    @DesignationTo NVARCHAR(100),
    @Date DATETIME2
AS
BEGIN
    UPDATE dbo.Promotion
    SET
        UserID = @UserID,
        DesignationFrom = @DesignationFrom,
        DesignationTo = @DesignationTo,
        Date = @Date
    WHERE PromotionId = @PromotionId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_UpdateResignation
    @ResignationId INT,
    @UserID INT,
    @DepartmentId INT,
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(500)
AS
BEGIN
    UPDATE dbo.Resignation
    SET UserID = @UserID,DepartmentId = @DepartmentId,NoticeDate = @NoticeDate,ResignDate = @ResignDate,Reason = @Reason
    WHERE ResignationId = @ResignationId
END;
GO

CREATE   PROCEDURE dbo.HrmsFs_UpdateTermination
    @TerminationId INT,
    @UserID INT,
    @TerminationType NVARCHAR(100),
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    UPDATE dbo.Termination
    SET UserID = @UserID,
        TerminationType = @TerminationType,
        NoticeDate = @NoticeDate,
        ResignDate = @ResignDate,
        Reason = @Reason
    WHERE TerminationId = @TerminationId
END;
GO

CREATE   PROC InsertPromotion
@UserID INT,
@DesignationFrom NVARCHAR(100),
@DesignationTo NVARCHAR(100),
@Date DATETIME2
AS
BEGIN
    INSERT INTO Promotion(UserID, DesignationFrom, DesignationTo, Date)
    VALUES(@UserID, @DesignationFrom, @DesignationTo, @Date)
END
GO

CREATE   PROC InsertResignation
    @UserID INT,
    @DepartmentId INT,
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(500)
AS
BEGIN
    INSERT INTO Resignation(UserID,DepartmentId,NoticeDate,ResignDate,Reason)
    VALUES(@UserID,@DepartmentId,@NoticeDate,@ResignDate,@Reason)
END
GO

CREATE   PROC InsertTermination
    @UserID INT,
    @TerminationType NVARCHAR(100),
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO Termination (UserID, TerminationType, NoticeDate, ResignDate, Reason)
    VALUES (@UserID, @TerminationType, @NoticeDate, @ResignDate, @Reason)
END
GO

CREATE   PROC InsertTicket
    @Subject NVARCHAR(200),
    @Description NVARCHAR(MAX),
    @Priority NVARCHAR(20),
    @RaisedBy INT
AS
BEGIN
    INSERT INTO Tickets (TicketTitle, EventCategory, Subject, TicketDescription, Priority, Status, Visibility, CreatedAt, RaisedBy)
    VALUES (@Subject, 'General', @Subject, @Description, @Priority, 'Open', 'Public', SYSDATETIME(), @RaisedBy)

    DECLARE @NewId INT = SCOPE_IDENTITY()

    UPDATE Tickets
    SET TicketNo = 'TKT-' + CAST(10000 + @NewId AS NVARCHAR(10))
    WHERE TicketId = @NewId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@NewId, NULL, 'Open', @RaisedBy, 'Ticket raised')

    SELECT @NewId AS TicketId
END
GO

CREATE   PROC InsertTicketAttachment
    @TicketId INT,
    @FileName NVARCHAR(255),
    @FilePath NVARCHAR(500),
    @UploadedBy INT
AS
BEGIN
    INSERT INTO TicketAttachment (TicketId, FileName, FilePath, UploadedBy, UploadedDate)
    VALUES (@TicketId, @FileName, @FilePath, @UploadedBy, SYSDATETIME())
END
GO

CREATE   PROC InsertTicketByAdmin
    @TicketTitle NVARCHAR(200),
    @EventCategory NVARCHAR(100),
    @Subject NVARCHAR(200),
    @AssignedTo INT,
    @Priority NVARCHAR(20),
    @Status NVARCHAR(30),
    @Description NVARCHAR(MAX),
    @Visibility NVARCHAR(10) = 'Public'
AS
BEGIN
    DECLARE @AdminId INT
    SELECT TOP 1 @AdminId = UserId FROM [User] WHERE FirstName = 'admin'

    IF @AdminId IS NULL
        SET @AdminId = @AssignedTo

    INSERT INTO Tickets (TicketTitle, EventCategory, Subject, AssignedBy, AssignedTo,
                         TicketDescription, Priority, Status, Visibility, CreatedAt, RaisedBy, AssignedDate)
    VALUES (@TicketTitle, @EventCategory, @Subject, @AdminId, NULLIF(@AssignedTo, 0),
            @Description, @Priority, @Status, @Visibility, SYSDATETIME(), @AdminId,
            CASE WHEN @AssignedTo > 0 THEN SYSDATETIME() ELSE NULL END)

    DECLARE @NewId INT = SCOPE_IDENTITY()

    UPDATE Tickets
    SET TicketNo = 'TKT-' + CAST(10000 + @NewId AS NVARCHAR(10))
    WHERE TicketId = @NewId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@NewId, NULL, @Status, @AdminId, 'Ticket created by admin')

    SELECT @NewId AS TicketId
END
GO

CREATE   PROC InsertTicketCategory
    @CategoryName NVARCHAR(100)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM TicketCategory WHERE CategoryName = @CategoryName)
        SELECT 0 AS Result
    ELSE
    BEGIN
        INSERT INTO TicketCategory (CategoryName) VALUES (@CategoryName)
        SELECT 1 AS Result
    END
END
GO

CREATE   PROC ReopenTicket
    @TicketId INT,
    @UserId INT,
    @Remarks NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET Status = 'Reopened', ResolvedDate = NULL
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Reopened', @UserId, @Remarks)
END
GO

CREATE   PROC ResolveTicket
    @TicketId INT,
    @ResolvedBy INT,
    @Solution NVARCHAR(MAX),
    @Notes NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    INSERT INTO TicketResolution (TicketId, ResolvedBy, Solution, ResolutionNotes, ResolvedDate)
    VALUES (@TicketId, @ResolvedBy, @Solution, @Notes, SYSDATETIME())

    UPDATE Tickets
    SET Status = 'Resolved', ResolvedDate = SYSDATETIME()
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Resolved', @ResolvedBy, 'Solution submitted')
END
GO

CREATE   PROCEDURE dbo.SaveTaskBoardProgress
    @ProjectId  int,
    @TaskId     int,
    @Percentage int,
    @DueDate    date
AS
BEGIN
    SET NOCOUNT ON;

    IF @Percentage IS NULL OR @Percentage NOT BETWEEN 0 AND 100
        THROW 50001, 'Percentage must be between 0 and 100.', 1;

    IF @DueDate IS NULL
        THROW 50002, 'Due date is required.', 1;

    INSERT INTO dbo.TaskBoards (ProjectId, TaskId, Percentage, DueDate)
    SELECT t.ProjectId, t.TaskId, @Percentage, @DueDate
    FROM dbo.Task AS t
    WHERE t.ProjectId = @ProjectId
      AND t.TaskId = @TaskId;

    IF @@ROWCOUNT = 0
        THROW 50003, 'The selected task does not belong to the selected project.', 1;
END;
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_AddDeductionType
    @DeductionName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SET @DeductionName = LTRIM(RTRIM(@DeductionName));

    IF @DeductionName IS NULL OR @DeductionName = ''
    BEGIN
        SELECT 'Please Enter Deduction Name' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM DeductionType
        WHERE LOWER(DeductionsName) = LOWER(@DeductionName)
    )
    BEGIN
        SELECT 'Deduction Type Already Exists' AS Message;
        RETURN;
    END

    INSERT INTO DeductionType (DeductionsName)
    VALUES (@DeductionName);

    SELECT 'Deduction Type Added Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_AddEarning
    @EarntypeId INT,
    @EarningsPercentage DECIMAL(18,2),
    @DepartmentId INT,
    @DesignationId INT,
    @CreatedBy NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @EarningsPercentage < 0 OR @EarningsPercentage > 100
    BEGIN
        SELECT 'Percentage Must Be Between 0 And 100' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM EarningType
        WHERE EarntypeId = @EarntypeId
    )
    BEGIN
        SELECT 'Earning Type Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Departments
        WHERE DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Department Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Designations
        WHERE DesignationId = @DesignationId
          AND DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Designation Does Not Belong To Selected Department' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM Earning
        WHERE EarntypeId = @EarntypeId
          AND DepartmentId = @DepartmentId
          AND DesignationId = @DesignationId
    )
    BEGIN
        SELECT 'This Earning Rule Already Exists' AS Message;
        RETURN;
    END

    INSERT INTO Earning
    (
        EarntypeId,
        EarningsPercentage,
        DepartmentId,
        DesignationId,
        CreatedBy,
        CreatedAt
    )
    VALUES
    (
        @EarntypeId,
        @EarningsPercentage,
        @DepartmentId,
        @DesignationId,
        @CreatedBy,
        SYSDATETIME()
    );

    SELECT 'Earning Added Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_AddEarningType
    @EarningName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SET @EarningName = LTRIM(RTRIM(@EarningName));

    IF @EarningName IS NULL OR @EarningName = ''
    BEGIN
        SELECT 'Please Enter Earning Name' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM EarningType
        WHERE LOWER(EarningName) = LOWER(@EarningName)
    )
    BEGIN
        SELECT 'Earning Type Already Exists' AS Message;
        RETURN;
    END

    INSERT INTO EarningType (EarningName)
    VALUES (@EarningName);

    SELECT 'Earning Type Added Successfully' AS Message;
END
GO

-- Source: Leave.sql
CREATE   PROCEDURE dbo.sp_AddLeaveType
    @LeaveType NVARCHAR(100)
AS
BEGIN
    SET @LeaveType = LTRIM(RTRIM(@LeaveType));

    IF @LeaveType IS NULL OR @LeaveType = ''
    BEGIN
        SELECT 'Please Enter Leave Type' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LeaveType = @LeaveType
    )
    BEGIN
        SELECT 'Leave Type Already Exists' AS Message;
        RETURN;
    END

    INSERT INTO MasterLeaveTypes (LeaveType)
    VALUES (@LeaveType);

    SELECT 'Leave Type Added Successfully' AS Message;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_Attendance_GetAdminList
    @Search NVARCHAR(100) = NULL,
    @Status NVARCHAR(30) = NULL,
    @DepartmentId INT = NULL,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.AttendanceId,
        A.UserId,
        A.[Date],
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        D.Name AS DepartmentName,
        A.Status,
        A.CheckIn,
        A.CheckOut,
        A.BreakHours,
        A.Late,
        A.ProductionHours
    FROM Attendance A
    INNER JOIN [User] U ON A.UserId = U.UserId
    LEFT JOIN Departments D ON U.DepartmentId = D.DepartmentId
    WHERE
        (@Search IS NULL OR
         U.FirstName LIKE '%' + @Search + '%' OR
         U.LastName LIKE '%' + @Search + '%')
        AND (@Status IS NULL OR A.Status = @Status)
        AND (@DepartmentId IS NULL OR U.DepartmentId = @DepartmentId)
        AND (@StartDate IS NULL OR A.[Date] >= @StartDate)
        AND (@EndDate IS NULL OR A.[Date] < DATEADD(DAY, 1, @EndDate))
    ORDER BY A.[Date] DESC;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_Attendance_GetFilteredReportData
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @Status NVARCHAR(30) = NULL,
    @Search NVARCHAR(100) = NULL,
    @SortOrder NVARCHAR(10) = 'DESC'
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.AttendanceId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        A.[Date],
        A.CheckIn,
        A.CheckOut,
        A.Status,
        A.WorkingHours,
        A.BreakHours,
        A.Late,
        A.ProductionHours
    FROM Attendance A
    INNER JOIN [User] U ON A.UserId = U.UserId
    WHERE
        (@StartDate IS NULL OR A.[Date] >= @StartDate)
        AND (@EndDate IS NULL OR A.[Date] < DATEADD(DAY, 1, @EndDate))
        AND (@Status IS NULL OR A.Status = @Status)
        AND (@Search IS NULL OR
             U.FirstName LIKE '%' + @Search + '%' OR
             U.LastName LIKE '%' + @Search + '%')
    ORDER BY
        CASE WHEN UPPER(@SortOrder) = 'ASC' THEN A.[Date] END ASC,
        CASE WHEN UPPER(@SortOrder) <> 'ASC' THEN A.[Date] END DESC;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_Attendance_GetListtoExport
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.AttendanceId,
        A.UserId,
        A.[Date],
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        D.Name AS DepartmentName,
        A.Status,
        A.CheckIn,
        A.CheckOut,
        A.BreakHours,
        A.Late,
        A.ProductionHours
    FROM Attendance A
    INNER JOIN [User] U ON A.UserId = U.UserId
    LEFT JOIN Departments D ON U.DepartmentId = D.DepartmentId
    WHERE CAST(A.[Date] AS DATE) = CAST(GETDATE() AS DATE)
    ORDER BY A.[Date] DESC;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_Attendance_GetReportData
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.AttendanceId,
        A.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        A.[Date],
        A.CheckIn,
        A.CheckOut,
        A.LunchIn,
        A.LunchOut,
        A.Status,
        A.WorkingHours,
        A.BreakHours,
        A.Late,
        A.ProductionHours
    FROM Attendance A
    INNER JOIN [User] U ON A.UserId = U.UserId
    ORDER BY A.[Date] DESC;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_Attendance_GetReportExportData
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.AttendanceId,
        A.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        A.[Date],
        A.CheckIn,
        A.CheckOut,
        A.LunchIn,
        A.LunchOut,
        A.Status,
        A.WorkingHours,
        A.BreakHours,
        A.Late,
        A.ProductionHours
    FROM Attendance A
    INNER JOIN [User] U ON A.UserId = U.UserId
    ORDER BY A.[Date] DESC;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_DeleteDeductionType
    @DeductionTypeId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM DeductionType
        WHERE DeductionTypeId = @DeductionTypeId
    )
    BEGIN
        SELECT 'Deduction Type Not Found' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM Deduction
        WHERE DeductionTypeId = @DeductionTypeId
    )
    BEGIN
        SELECT 'Cannot Delete: Deduction Type Is Already In Use' AS Message;
        RETURN;
    END

    DELETE FROM DeductionType
    WHERE DeductionTypeId = @DeductionTypeId;

    SELECT 'Deduction Type Deleted Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_DeleteEarningType
    @EarningTypeId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM EarningType
        WHERE EarntypeId = @EarningTypeId
    )
    BEGIN
        SELECT 'Earning Type Not Found' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM Earning
        WHERE EarntypeId = @EarningTypeId
    )
    BEGIN
        SELECT 'Cannot Delete: Earning Type Is Already In Use' AS Message;
        RETURN;
    END

    DELETE FROM EarningType
    WHERE EarntypeId = @EarningTypeId;

    SELECT 'Earning Type Deleted Successfully' AS Message;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_EditAttendence
    @attendid INT,
    @date DATE,
    @checkin DATETIME = NULL,
    @checkout DATETIME = NULL,
    @late INT,
    @BreackHours DECIMAL(9,2),
    @ProductionHours DECIMAL(9,2),
    @status VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Attendance
    SET
        [Date] = @date,
        CheckIn = @checkin,
        CheckOut = @checkout,
        Late = @late,
        BreakHours = @BreackHours,
        ProductionHours = @ProductionHours,
        [Status] = @status
    WHERE AttendanceId = @attendid;
END
GO

CREATE   PROCEDURE dbo.sp_Employee_AddTimesheet
    @UserId INT,
    @ProjectId INT,
    @WorkDate DATE,
    @WorkHours DECIMAL(9,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF @WorkHours <= 0
    BEGIN
        SELECT 'Hours Must Be Greater Than Zero' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1
        FROM AllProjects
        WHERE ProjectId = @ProjectId
    )
    BEGIN
        SELECT 'Project Not Found' AS Message;
        RETURN;
    END

    INSERT INTO Timesheets
    (
        UserId,
        ProjectId,
        [Date],
        CreatedBy,
        CreatedAt,
        WorkHours,
        [Status]
    )
    SELECT
        @UserId,
        @ProjectId,
        @WorkDate,
        CONCAT(FirstName, ' ', LastName),
        SYSDATETIME(),
        @WorkHours,
        'Draft'
    FROM dbo.[User]
    WHERE UserId = @UserId;

    IF @@ROWCOUNT = 0
    BEGIN
        SELECT 'Employee Not Found' AS Message;
        RETURN;
    END

    SELECT 'Timesheet Added Successfully' AS Message;
END
GO

CREATE   PROCEDURE dbo.sp_Employee_CheckIn
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM Attendance
        WHERE UserId = @UserId
          AND [Date] >= CAST(GETDATE() AS DATE)
          AND [Date] < DATEADD(DAY, 1, CAST(GETDATE() AS DATE))
    )
    BEGIN
        UPDATE Attendance
        SET CheckIn = GETDATE(),
            [Status] = 'Present'
        WHERE UserId = @UserId
          AND [Date] >= CAST(GETDATE() AS DATE)
          AND [Date] < DATEADD(DAY, 1, CAST(GETDATE() AS DATE))
          AND CheckIn IS NULL;

        IF @@ROWCOUNT = 0
        BEGIN
            SELECT 'Already Checked In' AS Message;
            RETURN;
        END
    END
    ELSE
    BEGIN
        INSERT INTO Attendance
        (
            UserId,
            [Date],
            CheckIn,
            [Status],
            WorkingHours,
            OvertimeHours,
            Late,
            BreakHours,
            ProductionHours
        )
        VALUES
        (
            @UserId,
            CAST(GETDATE() AS DATE),
            GETDATE(),
            'Present',
            0,
            0,
            0,
            0,
            0
        );
    END

    SELECT 'Check-In Successful' AS Message;
END
GO

CREATE   PROCEDURE dbo.sp_Employee_CheckOut
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME = GETDATE();
    DECLARE @AttendanceId INT;
    DECLARE @CheckIn DATETIME;
    DECLARE @LunchIn DATETIME2, @LunchOut DATETIME2, @LunchHours DECIMAL(9,2);

    SELECT TOP 1
        @AttendanceId = AttendanceId,
        @CheckIn = CheckIn, @LunchIn = LunchIn, @LunchOut = LunchOut, @LunchHours = BreakHours
    FROM Attendance
    WHERE UserId = @UserId
      AND [Date] >= CAST(GETDATE() AS DATE)
      AND [Date] < DATEADD(DAY, 1, CAST(GETDATE() AS DATE))
      AND CheckIn IS NOT NULL
      AND CheckOut IS NULL
    ORDER BY AttendanceId DESC;

    IF @AttendanceId IS NULL
    BEGIN
        SELECT 'Check-In Not Found Or Already Checked Out' AS Message;
        RETURN;
    END

    IF @LunchIn IS NOT NULL AND @LunchOut IS NULL
    BEGIN
        SELECT 'Use Lunch Out before checking out.' AS Message;
        RETURN;
    END

    DECLARE @WorkedHrs DECIMAL(9,2) = ROUND(DATEDIFF(MINUTE, @CheckIn, @Now) / 60.0, 2);
    IF @WorkedHrs < 0 SET @WorkedHrs = 0;

    DECLARE @BreakHrs DECIMAL(9,2) = CASE WHEN @LunchOut IS NOT NULL THEN @LunchHours WHEN @WorkedHrs >= 4 THEN 0.50 ELSE 0 END;
    DECLARE @ProdHrs DECIMAL(9,2) = CASE WHEN @WorkedHrs > @BreakHrs THEN ROUND(@WorkedHrs - @BreakHrs, 2) ELSE 0 END;

    UPDATE Attendance
    SET
        CheckOut = @Now,
        WorkingHours = @WorkedHrs,
        BreakHours = @BreakHrs,
        ProductionHours = @ProdHrs,
        [Status] = 'Present'
    WHERE AttendanceId = @AttendanceId AND CheckOut IS NULL
      AND (LunchIn IS NULL OR LunchOut IS NOT NULL);

    SELECT CASE WHEN @@ROWCOUNT = 1 THEN 'Check-Out Successful'
        ELSE 'Check-Out Not Available' END AS Message;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_GetAttendanceDashboard
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ISNULL(SUM(CASE
            WHEN CAST([Date] AS DATE) = CAST(GETDATE() AS DATE)
            THEN WorkingHours ELSE 0 END), 0) AS TodayHours,

        ISNULL(SUM(CASE
            WHEN [Date] >= DATEADD(DAY, 1 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))
            AND [Date] < DATEADD(DAY, 1, CAST(GETDATE() AS DATE))
            THEN WorkingHours ELSE 0 END), 0) AS WeekHours,

        ISNULL(SUM(CASE
            WHEN YEAR([Date]) = YEAR(GETDATE())
             AND MONTH([Date]) = MONTH(GETDATE())
            THEN WorkingHours ELSE 0 END), 0) AS MonthHours,

        ISNULL(SUM(CASE
            WHEN YEAR([Date]) = YEAR(GETDATE())
             AND MONTH([Date]) = MONTH(GETDATE())
            THEN ProductionHours ELSE 0 END), 0) AS MonthProductionHours,

        ISNULL(SUM(CASE
            WHEN YEAR([Date]) = YEAR(GETDATE())
             AND MONTH([Date]) = MONTH(GETDATE())
            THEN BreakHours ELSE 0 END), 0) AS MonthBreakHours

    FROM Attendance
    WHERE UserId = @UserId
      AND YEAR([Date]) = YEAR(GETDATE());
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_GetAttendanceExport
    @UserId INT,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @Status NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        AttendanceId,
        [Date],
        CheckIn,
        CheckOut,
        [Status],
        WorkingHours,
        BreakHours,
        Late,
        ProductionHours
    FROM Attendance
    WHERE
        UserId = @UserId
        AND (@StartDate IS NULL OR [Date] >= @StartDate)
        AND (@EndDate IS NULL OR [Date] < DATEADD(DAY, 1, @EndDate))
        AND (@Status IS NULL OR [Status] = @Status)
    ORDER BY [Date] DESC;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_GetAttendanceHistory
    @UserId INT,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @Status NVARCHAR(30) = NULL,
    @Search NVARCHAR(100) = NULL,
    @SortOrder NVARCHAR(10) = 'DESC',
    @PageNumber INT = 1,
    @PageSize INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 SET @PageSize = 10;

    SELECT
        AttendanceId,
        [Date],
        CheckIn,
        CheckOut,
        [Status],
        BreakHours,
        Late,
        ProductionHours,
        WorkingHours,
        COUNT(*) OVER() AS TotalRecords
    FROM Attendance
    WHERE
        UserId = @UserId
        AND (@StartDate IS NULL OR [Date] >= @StartDate)
        AND (@EndDate IS NULL OR [Date] < DATEADD(DAY, 1, @EndDate))
        AND (@Status IS NULL OR [Status] = @Status)
        AND
        (
            @Search IS NULL
            OR CONVERT(NVARCHAR(30), [Date], 23) LIKE '%' + @Search + '%'
            OR [Status] LIKE '%' + @Search + '%'
        )
    ORDER BY
        CASE WHEN UPPER(@SortOrder) = 'ASC' THEN [Date] END ASC,
        CASE WHEN UPPER(@SortOrder) <> 'ASC' THEN [Date] END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

CREATE   PROCEDURE dbo.sp_Employee_GetAttendanceSummary
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @EmployeeName NVARCHAR(200) = 'Employee';

    SELECT @EmployeeName = LTRIM(RTRIM(ISNULL(FirstName, '') + ' ' + ISNULL(LastName, '')))
    FROM [User]
    WHERE UserId = @UserId;

    DECLARE @TodayProd DECIMAL(9,2) = 0;
    DECLARE @TodayWork DECIMAL(9,2) = 0;
    DECLARE @TodayBreak DECIMAL(9,2) = 0;
    DECLARE @WeekWork DECIMAL(9,2) = 0;
    DECLARE @MonthWork DECIMAL(9,2) = 0;
    DECLARE @MonthProd DECIMAL(9,2) = 0;
    DECLARE @MonthOvertime DECIMAL(9,2) = 0;
    DECLARE @TodayCheckIn DATETIME = NULL;
    DECLARE @TodayCheckOut DATETIME = NULL;
    DECLARE @LunchIn DATETIME2, @LunchOut DATETIME2;
    DECLARE @TodayStatus NVARCHAR(30) = 'Not Checked In';

    SELECT
        @TodayProd = ISNULL(SUM(ProductionHours), 0),
        @TodayWork = ISNULL(SUM(WorkingHours), 0),
        @TodayBreak = ISNULL(SUM(BreakHours), 0)
    FROM dbo.Attendance
    WHERE UserId = @UserId AND [Date] >= @Today AND [Date] < DATEADD(DAY, 1, @Today);

    SELECT TOP (1) @TodayCheckIn = CheckIn, @TodayCheckOut = CheckOut,
        @LunchIn = LunchIn, @LunchOut = LunchOut, @TodayStatus = [Status]
    FROM dbo.Attendance
    WHERE UserId = @UserId AND [Date] >= @Today AND [Date] < DATEADD(DAY, 1, @Today)
    ORDER BY CASE WHEN CheckIn IS NOT NULL AND CheckOut IS NULL THEN 0
                  WHEN CheckIn IS NOT NULL THEN 1 ELSE 2 END, AttendanceId DESC;

    SELECT @WeekWork = ISNULL(SUM(WorkingHours), 0)
    FROM Attendance
    WHERE UserId = @UserId
      AND [Date] >= DATEADD(DAY, 1 - DATEPART(WEEKDAY, @Today), @Today)
      AND [Date] < DATEADD(DAY, 1, @Today);

    SELECT
        @MonthWork = ISNULL(SUM(WorkingHours), 0),
        @MonthProd = ISNULL(SUM(ProductionHours), 0),
        @MonthOvertime = ISNULL(SUM(CASE WHEN ProductionHours > 8 THEN ProductionHours - 8 ELSE 0 END), 0)
    FROM Attendance
    WHERE UserId = @UserId
      AND YEAR([Date]) = YEAR(@Today)
      AND MONTH([Date]) = MONTH(@Today);

    SELECT
        @EmployeeName AS EmployeeName,
        @TodayProd AS TodayProductionHours,
        CAST(9.00 AS DECIMAL(9,2)) AS TargetDailyHours,
        @WeekWork AS WeekHours,
        CAST(40.00 AS DECIMAL(9,2)) AS TargetWeeklyHours,
        @MonthWork AS MonthHours,
        CAST(160.00 AS DECIMAL(9,2)) AS TargetMonthlyHours,
        @MonthOvertime AS MonthOvertimeHours,
        CAST(28.00 AS DECIMAL(9,2)) AS TargetOvertimeHours,
        @TodayWork AS TotalWorkingHours,
        @TodayBreak AS BreakHours,
        CASE WHEN @TodayProd > 8 THEN @TodayProd - 8 ELSE 0 END AS OvertimeHours,
        @TodayCheckIn AS CheckInTime,
        @TodayCheckOut AS CheckOutTime,
        @LunchIn AS LunchInTime,
        @LunchOut AS LunchOutTime,
        @TodayStatus AS TodayStatus;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_GetAttendanceTimeline
    @UserId INT,
    @Date DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Date IS NULL
        SET @Date = CAST(GETDATE() AS DATE);

    SELECT
        AttendanceId,
        [Date],
        CheckIn,
        CheckOut,
        WorkingHours,
        ProductionHours,
        BreakHours,
        Late,
        [Status]
    FROM Attendance
    WHERE UserId = @UserId
      AND [Date] >= @Date
      AND [Date] < DATEADD(DAY, 1, @Date);
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_GetDepartmentLeaveDetails
    @UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        DL.DepartmentLeavesId,
        DL.DepartmentId,
        D.Name AS DepartmentName,
        DL.LeaveTypeId,
        M.LeaveType,
        DL.LeavesCount,
        DL.Status
    FROM DepartmentLeaves DL
    INNER JOIN Departments D
        ON DL.DepartmentId = D.DepartmentId
    INNER JOIN MasterLeaveTypes M
        ON DL.LeaveTypeId = M.LeaveTypeId
    ORDER BY DL.DepartmentLeavesId DESC;
END
GO

CREATE   PROCEDURE dbo.sp_Employee_GetTimesheetExport
    @UserId INT,
    @Period NVARCHAR(20) = 'All',
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        T.TimesheetId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        P.ProjectName,
        T.[Date] AS CreatedAt,
        T.WorkHours,
        T.Status
    FROM Timesheets T
    INNER JOIN [User] U
        ON T.UserId = U.UserId
    INNER JOIN AllProjects P
        ON T.ProjectId = P.ProjectId
    WHERE
        T.UserId = @UserId
        AND (@Search IS NULL OR P.ProjectName LIKE '%' + @Search + '%')
        AND
        (
            @Period = 'All'
            OR (@Period = 'Weekly'
                AND T.[Date] >= DATEADD(DAY, -6, CAST(GETDATE() AS DATE)))
            OR (@Period = 'Monthly'
                AND MONTH(T.[Date]) = MONTH(GETDATE())
                AND YEAR(T.[Date]) = YEAR(GETDATE()))
        )
    ORDER BY T.[Date] DESC;
END
GO

CREATE   PROCEDURE dbo.sp_Employee_GetTimesheetList
    @UserId INT,
    @Period NVARCHAR(20) = 'All',
    @Search NVARCHAR(100) = NULL,
    @SortOrder NVARCHAR(10) = 'DESC',
    @PageNumber INT = 1,
    @PageSize INT = 5
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 SET @PageSize = 5;

    SELECT
        T.TimesheetId,
        T.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        P.ProjectName,
        T.[Date] AS CreatedAt,
        T.WorkHours,
        T.Status,
        T.ProjectId,
        COUNT(*) OVER() AS TotalRecords
    FROM Timesheets T
    INNER JOIN [User] U
        ON T.UserId = U.UserId
    INNER JOIN AllProjects P
        ON T.ProjectId = P.ProjectId
    WHERE
        T.UserId = @UserId
        AND
        (
            @Search IS NULL
            OR P.ProjectName LIKE '%' + @Search + '%'
        )
        AND
        (
            @Period = 'All'
            OR (@Period = 'Weekly'
                AND T.[Date] >= DATEADD(DAY, -6, CAST(GETDATE() AS DATE)))
            OR (@Period = 'Monthly'
                AND MONTH(T.[Date]) = MONTH(GETDATE())
                AND YEAR(T.[Date]) = YEAR(GETDATE()))
        )
    ORDER BY
        CASE WHEN UPPER(@SortOrder) = 'ASC' THEN T.[Date] END ASC,
        CASE WHEN UPPER(@SortOrder) <> 'ASC' THEN T.[Date] END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_GetTodayAttendance
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        AttendanceId,
        UserId,
        [Date],
        CheckIn,
        CheckOut,
        Status,
        BreakHours,
        Late,
        ProductionHours,
        WorkingHours
    FROM Attendance
    WHERE UserId = @UserId
      AND [Date] >= CAST(GETDATE() AS DATE)
      AND [Date] < DATEADD(DAY, 1, CAST(GETDATE() AS DATE));
END
GO

CREATE   PROCEDURE dbo.sp_Employee_PunchLunch
    @UserId INT,
    @LunchOut BIT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME2 = SYSDATETIME();
    DECLARE @Today DATE = CAST(@Now AS DATE);

    ;WITH CurrentAttendance AS
    (
        SELECT TOP (1) LunchIn, LunchOut, BreakHours
        FROM dbo.Attendance WITH (UPDLOCK)
        WHERE UserId = @UserId AND [Date] >= @Today AND [Date] < DATEADD(DAY, 1, @Today)
          AND CheckIn IS NOT NULL AND CheckOut IS NULL
        ORDER BY AttendanceId DESC
    )
    UPDATE CurrentAttendance
    SET LunchIn = CASE WHEN @LunchOut = 0 THEN @Now ELSE LunchIn END,
        LunchOut = CASE WHEN @LunchOut = 1 THEN @Now ELSE LunchOut END,
        BreakHours = CASE WHEN @LunchOut = 1 THEN DATEDIFF(SECOND, LunchIn, @Now) / 3600.0 ELSE BreakHours END
    WHERE LunchOut IS NULL
      AND ((@LunchOut = 0 AND LunchIn IS NULL) OR (@LunchOut = 1 AND LunchIn <= @Now));

    IF @@ROWCOUNT = 0
        SELECT 'Lunch punch unavailable for the current attendance record.' AS Message;
    ELSE
        SELECT CASE WHEN @LunchOut = 1 THEN 'Lunch Out Successful' ELSE 'Lunch In Successful' END AS Message;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Employee_SendTimesheetForApproval
    @UserId INT,
    @TimesheetIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@TimesheetIds)), '') IS NULL
    BEGIN
        SELECT 'Please Select At Least One Timesheet' AS Message;
        RETURN;
    END

    UPDATE Timesheets
    SET [Status] = 'Pending Approval'
    WHERE UserId = @UserId
      AND [Status] <> 'Approved'
      AND [Status] <> 'Pending Approval'
      AND TimesheetId IN
      (
          SELECT TRY_CONVERT(INT, value)
          FROM STRING_SPLIT(@TimesheetIds, ',')
          WHERE TRY_CONVERT(INT, value) IS NOT NULL
      );

    SELECT CONCAT(@@ROWCOUNT, ' Timesheet(s) Sent For Approval') AS Message;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_EmployeeLeave_Apply
    @UserId INT,
    @LeaveTypeId INT,
    @StartDate DATE,
    @EndDate DATE,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TotalLeaves INT;
    DECLARE @UsedLeaves INT;
    DECLARE @PendingLeaves INT;
    DECLARE @AvailableLeaves INT;
    DECLARE @NumberOfDays INT;

    SET @Reason = LTRIM(RTRIM(@Reason));

    -- 1. Check employee exists
    IF NOT EXISTS
    (
        SELECT 1
        FROM [User]
        WHERE UserId = @UserId
    )
    BEGIN
        SELECT 'Employee Not Found' AS Message;
        RETURN;
    END

    -- 2. Validate dates
    IF @StartDate IS NULL OR @EndDate IS NULL
    BEGIN
        SELECT 'Please Select Start Date And End Date' AS Message;
        RETURN;
    END

    IF @StartDate > @EndDate
    BEGIN
        SELECT 'End Date Cannot Be Before Start Date' AS Message;
        RETURN;
    END

    IF @StartDate < CAST(GETDATE() AS DATE)
    BEGIN
        SELECT 'Past Dates Are Not Allowed' AS Message;
        RETURN;
    END

    -- 3. Validate reason
    IF @Reason IS NULL OR @Reason = ''
    BEGIN
        SELECT 'Please Enter Reason' AS Message;
        RETURN;
    END

    -- 4. Check active leave allocation
    IF NOT EXISTS
    (
        SELECT 1
        FROM LeaveBalances LB
        INNER JOIN DepartmentLeaves DL
            ON LB.DepartmentLeavesId = DL.DepartmentLeavesId
        WHERE LB.UserId = @UserId
          AND LB.LeaveTypeId = @LeaveTypeId
          AND DL.Status = 'Active'
    )
    BEGIN
        SELECT 'Leave Type Is Not Allocated Or Is Inactive' AS Message;
        RETURN;
    END

    SELECT
        @TotalLeaves = ISNULL(SUM(LB.TotalLeaves), 0),
        @UsedLeaves = ISNULL(SUM(LB.UsedLeaves), 0)
    FROM LeaveBalances LB
    INNER JOIN DepartmentLeaves DL
        ON LB.DepartmentLeavesId = DL.DepartmentLeavesId
    WHERE LB.UserId = @UserId
      AND LB.LeaveTypeId = @LeaveTypeId
      AND DL.Status = 'Active';

    -- 5. Calculate pending leave days so user cannot over-apply
    SELECT
        @PendingLeaves = ISNULL(SUM(NumberOfDays), 0)
    FROM LeaveRequests
    WHERE UserId = @UserId
      AND LeaveTypeId = @LeaveTypeId
      AND Status = 'Pending';

    SET @NumberOfDays = DATEDIFF(DAY, @StartDate, @EndDate) + 1;
    SET @AvailableLeaves = @TotalLeaves - @UsedLeaves - @PendingLeaves;

    IF @NumberOfDays > @AvailableLeaves
    BEGIN
        SELECT 'Insufficient Remaining Leaves' AS Message;
        RETURN;
    END

    -- 6. Check overlapping requests
    IF EXISTS
    (
        SELECT 1
        FROM LeaveRequests
        WHERE UserId = @UserId
          AND Status IN ('Pending', 'Approved')
          AND @StartDate <= CAST(EndDate AS DATE)
          AND @EndDate >= CAST(StartDate AS DATE)
    )
    BEGIN
        SELECT 'Leave Request Already Exists For Selected Dates' AS Message;
        RETURN;
    END

    -- 7. Insert leave request
    INSERT INTO LeaveRequests
    (
        UserId,
        LeaveTypeId,
        StartDate,
        EndDate,
        NumberOfDays,
        Reason,
        ApprovedBy,
        Status,
        StatusHistory
    )
    VALUES
    (
        @UserId,
        @LeaveTypeId,
        @StartDate,
        @EndDate,
        @NumberOfDays,
        @Reason,
        NULL,
        'Pending',
        'Applied on ' + CONVERT(NVARCHAR(30), GETDATE(), 120)
    );

    SELECT 'Leave Applied Successfully' AS Message;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_EmployeeLeave_GetRequests
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        LR.LeaveRequestId,
        LR.LeaveTypeId,
        M.LeaveType,
        LR.StartDate,
        LR.EndDate,
        LR.NumberOfDays,
        LR.Reason,
        LR.Status,
        LR.StatusHistory
    FROM LeaveRequests LR
    INNER JOIN MasterLeaveTypes M
        ON LR.LeaveTypeId = M.LeaveTypeId
    WHERE LR.UserId = @UserId
    ORDER BY LR.LeaveRequestId DESC;
END
GO

-- Source: Leave.sql
CREATE   PROCEDURE dbo.sp_EmployeeLeave_GetSummary
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        M.LeaveTypeId,
        M.LeaveType,
        SUM(LB.TotalLeaves) AS TotalLeaves,
        SUM(LB.UsedLeaves) AS UsedLeaves,
        SUM(LB.TotalLeaves - LB.UsedLeaves) AS RemainingLeaves
    FROM LeaveBalances LB
    INNER JOIN MasterLeaveTypes M
        ON LB.LeaveTypeId = M.LeaveTypeId
    WHERE LB.UserId = @UserId
    GROUP BY
        M.LeaveTypeId,
        M.LeaveType
    ORDER BY M.LeaveTypeId;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_EmployeeLeave_GetTypes
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        M.LeaveTypeId,
        M.LeaveType,
        SUM(LB.TotalLeaves - LB.UsedLeaves) AS RemainingLeaves
    FROM LeaveBalances LB
    INNER JOIN MasterLeaveTypes M
        ON LB.LeaveTypeId = M.LeaveTypeId
    INNER JOIN DepartmentLeaves DL
        ON LB.DepartmentLeavesId = DL.DepartmentLeavesId
    WHERE
        LB.UserId = @UserId
        AND DL.Status = 'Active'
    GROUP BY
        M.LeaveTypeId,
        M.LeaveType
    HAVING SUM(LB.TotalLeaves - LB.UsedLeaves) > 0
    ORDER BY M.LeaveType;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_GetAdmin_Dashboard
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        COUNT(*) AS Total_Records,
        SUM(CASE WHEN Status = 'Present' THEN 1 ELSE 0 END) AS PresentDays,
        SUM(CASE WHEN Status = 'Absent' THEN 1 ELSE 0 END) AS AbsentDays,
        SUM(CASE WHEN Status = 'Half Day' THEN 1 ELSE 0 END) AS HalfDays,
        SUM(CASE WHEN Late > 0 THEN 1 ELSE 0 END) AS Late
    FROM Attendance
    WHERE CAST([Date] AS DATE) = CAST(GETDATE() AS DATE);
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_GetAttendence
    @attendId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM Attendance
    WHERE AttendanceId = @attendId;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_GetDeductions
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        D.DeductionId,
        D.DeductionTypeId,
        DT.DeductionsName,
        D.DeductionPercentage,
        D.DepartmentId,
        DP.Name AS DepartmentName,
        D.DesignationId,
        DS.Name AS DesignationName,
        D.CreatedAt
    FROM Deduction D
    INNER JOIN DeductionType DT ON D.DeductionTypeId = DT.DeductionTypeId
    INNER JOIN Departments DP ON D.DepartmentId = DP.DepartmentId
    INNER JOIN Designations DS ON D.DesignationId = DS.DesignationId
    ORDER BY D.DeductionId DESC;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_GetDepartment
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentId, Name
    FROM Departments
    ORDER BY Name;
END
GO

-- Source: AdminAttendance.sql
CREATE   PROCEDURE dbo.sp_GetDesignationByDepartment
    @DepartmentId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DesignationId, Name
    FROM Designations
    WHERE DepartmentId = @DepartmentId
    ORDER BY Name;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_GetEarnings
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        E.EarningsId,
        E.EarntypeId,
        ET.EarningName,
        E.EarningsPercentage,
        E.DepartmentId,
        DP.Name AS DepartmentName,
        E.DesignationId,
        DS.Name AS DesignationName,
        E.CreatedAt
    FROM Earning E
    INNER JOIN EarningType ET ON E.EarntypeId = ET.EarntypeId
    INNER JOIN Departments DP ON E.DepartmentId = DP.DepartmentId
    INNER JOIN Designations DS ON E.DesignationId = DS.DesignationId
    ORDER BY E.EarningsId DESC;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Leave_AddLeaveType
    @LeaveType NVARCHAR(100),
    @Status NVARCHAR(20) = 'Active'
AS
BEGIN
    SET NOCOUNT ON;

    SET @LeaveType = LTRIM(RTRIM(@LeaveType));

    IF @LeaveType IS NULL OR @LeaveType = ''
    BEGIN
        SELECT 'Please Enter Leave Type' AS Message;
        RETURN;
    END

    IF EXISTS (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LOWER(LTRIM(RTRIM(LeaveType))) = LOWER(@LeaveType)
    )
    BEGIN
        SELECT 'Leave Type Already Exists' AS Message;
        RETURN;
    END

    INSERT INTO MasterLeaveTypes (LeaveType, [Status])
    VALUES (@LeaveType, @Status);

    SELECT 'Leave Type Added Successfully' AS Message;
END
GO

CREATE   PROCEDURE dbo.sp_Leave_AllocateDepartmentLeaves
    @DepartmentId INT,
    @LeaveTypeId INT,
    @LeavesCount INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @LeavesCount <= 0
    BEGIN
        SELECT 'Leaves Must Be Greater Than Zero' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Departments
        WHERE DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Department Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM MasterLeaveTypes
        WHERE LeaveTypeId = @LeaveTypeId
    )
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM MasterLeaveTypes WHERE LeaveTypeId = @LeaveTypeId AND [Status] = 'Inactive')
    BEGIN
        SELECT 'Leave Type Is Inactive' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM DepartmentLeaves
        WHERE DepartmentId = @DepartmentId
          AND LeaveTypeId = @LeaveTypeId
          AND Status = 'Inactive'
    )
    BEGIN
        SELECT 'Leave Type Is Inactive' AS Message;
        RETURN;
    END

    BEGIN TRANSACTION;

    DECLARE @DepartmentLeavesId INT;

    SELECT @DepartmentLeavesId = DepartmentLeavesId
    FROM DepartmentLeaves WITH (UPDLOCK, HOLDLOCK)
    WHERE DepartmentId = @DepartmentId
      AND LeaveTypeId = @LeaveTypeId;

    IF @DepartmentLeavesId IS NULL
    BEGIN
        INSERT INTO DepartmentLeaves
        (
            DepartmentId,
            LeaveTypeId,
            LeavesCount,
            Status
        )
        VALUES
        (
            @DepartmentId,
            @LeaveTypeId,
            @LeavesCount,
            'Active'
        );

        SET @DepartmentLeavesId = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE DepartmentLeaves
        SET LeavesCount = LeavesCount + @LeavesCount
        WHERE DepartmentLeavesId = @DepartmentLeavesId;
    END

    -- Update existing employee leave balances
    UPDATE LeaveBalances
    SET TotalLeaves = TotalLeaves + @LeavesCount
    WHERE LeaveTypeId = @LeaveTypeId
      AND UserId IN
      (
          SELECT UserId
          FROM [User]
          WHERE DepartmentId = @DepartmentId
      );

    -- Insert balances for employees who do not have a balance yet
    INSERT INTO LeaveBalances
    (
        UserId,
        DepartmentLeavesId,
        LeaveTypeId,
        TotalLeaves,
        UsedLeaves
    )
    SELECT
        U.UserId,
        @DepartmentLeavesId,
        @LeaveTypeId,
        @LeavesCount,
        0
    FROM [User] U
    WHERE U.DepartmentId = @DepartmentId
      AND NOT EXISTS
      (
          SELECT 1
          FROM LeaveBalances LB
          WHERE LB.UserId = U.UserId
            AND LB.LeaveTypeId = @LeaveTypeId
      );

    COMMIT TRANSACTION;

    SELECT 'Department Leave Allocated Successfully' AS Message;
END
GO

-- Source: Manager_Sp.sql
CREATE   PROCEDURE dbo.sp_Leave_ApproveRequest
    @LeaveRequestId INT,
    @ManagerName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE L
    SET
        L.Status = 'Approved',
        L.ApprovedBy = @ManagerName
    FROM LeaveRequests L
    INNER JOIN [User] U
        ON L.UserId = U.UserId
    WHERE
        L.LeaveRequestId = @LeaveRequestId
        AND U.ReportingManager = @ManagerName
        AND L.Status = 'Pending';

    IF @@ROWCOUNT = 0
    BEGIN
        SELECT 'Leave Request Not Found Or Already Processed' AS Message;
        RETURN;
    END

    SELECT 'Leave Request Approved Successfully' AS Message;
END
GO

-- Source: Leave.sql
CREATE   PROCEDURE dbo.sp_Leave_DeleteDepartmentLeave
    @DepartmentLeavesId INT
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM LeaveBalances
        WHERE DepartmentLeavesId = @DepartmentLeavesId
    )
    BEGIN
        SELECT 'Employee Leave Balances Are Linked' AS Message;
        RETURN;
    END

    DELETE FROM DepartmentLeaves
    WHERE DepartmentLeavesId = @DepartmentLeavesId;

    IF @@ROWCOUNT = 0
    BEGIN
        SELECT 'Department Leave Record Not Found' AS Message;
        RETURN;
    END

    SELECT 'Department Leave Deleted Successfully' AS Message;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Leave_DeleteLeaveType
    @LeaveTypeId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LeaveTypeId = @LeaveTypeId
    )
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM LeaveRequests WHERE LeaveTypeId = @LeaveTypeId)
       OR EXISTS (SELECT 1 FROM DepartmentLeaves WHERE LeaveTypeId = @LeaveTypeId)
       OR EXISTS (SELECT 1 FROM LeaveBalances WHERE LeaveTypeId = @LeaveTypeId)
    BEGIN
        SELECT 'Cannot Delete: Leave Type Is Already In Use' AS Message;
        RETURN;
    END

    DELETE FROM MasterLeaveTypes
    WHERE LeaveTypeId = @LeaveTypeId;

    SELECT 'Leave Type Deleted Successfully' AS Message;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Leave_GetAllDepartmentLeaveDetails
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        DL.DepartmentLeavesId,
        DL.DepartmentId,
        D.Name AS DepartmentName,
        DL.LeaveTypeId,
        M.LeaveType,
        DL.LeavesCount,
        ISNULL(DL.Status, 'Active') AS Status
    FROM DepartmentLeaves DL
    INNER JOIN Departments D
        ON DL.DepartmentId = D.DepartmentId
    INNER JOIN MasterLeaveTypes M
        ON DL.LeaveTypeId = M.LeaveTypeId
    ORDER BY DL.DepartmentLeavesId DESC;
END
GO

-- Source: Leave.sql
CREATE   PROCEDURE dbo.sp_Leave_GetDepartmentLeaveDetails
    @DepartmentId INT = NULL,
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        DL.DepartmentLeavesId,
        DL.DepartmentId,
        D.Name AS DepartmentName,
        DL.LeaveTypeId,
        M.LeaveType,
        DL.LeavesCount,
        DL.Status
    FROM DepartmentLeaves DL
    INNER JOIN Departments D
        ON DL.DepartmentId = D.DepartmentId
    INNER JOIN MasterLeaveTypes M
        ON DL.LeaveTypeId = M.LeaveTypeId
    WHERE
        (@DepartmentId IS NULL OR @DepartmentId = 0 OR DL.DepartmentId = @DepartmentId)
        AND (@Search IS NULL OR LTRIM(RTRIM(@Search)) = '' OR
             D.Name LIKE '%' + @Search + '%' OR
             M.LeaveType LIKE '%' + @Search + '%')
    ORDER BY DL.DepartmentLeavesId DESC;
END
GO

-- Source: Leave.sql
CREATE   PROCEDURE dbo.sp_Leave_GetDepartments
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentId, Name
    FROM Departments
    ORDER BY Name;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Leave_GetLeaveTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        LeaveTypeId,
        LeaveType,
        ISNULL([Status], 'Active') AS [Status]
    FROM MasterLeaveTypes
    ORDER BY LeaveTypeId DESC;
END
GO

-- Source: Manager_Sp.sql
CREATE   PROCEDURE dbo.sp_Leave_GetManagerLeaveRequests
    @ManagerName NVARCHAR(100),
    @LeaveTypeId INT = NULL,
    @Search NVARCHAR(100) = NULL,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @SortOrder NVARCHAR(10) = 'DESC',
    @PageNumber INT = 1,
    @PageSize INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 SET @PageSize = 10;

    SELECT
        L.LeaveRequestId,
        L.LeaveTypeId,
        M.LeaveType,
        L.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        L.ApprovedBy,
        L.StartDate,
        L.EndDate,
        L.Reason,
        L.NumberOfDays,
        L.Status,
        COUNT(*) OVER() AS TotalRecords
    FROM LeaveRequests L
    INNER JOIN [User] U
        ON L.UserId = U.UserId
    INNER JOIN MasterLeaveTypes M
        ON L.LeaveTypeId = M.LeaveTypeId
    WHERE
        U.ReportingManager = @ManagerName
        AND (@LeaveTypeId IS NULL OR L.LeaveTypeId = @LeaveTypeId)
        AND (@Search IS NULL OR
             U.FirstName LIKE '%' + @Search + '%' OR
             U.LastName LIKE '%' + @Search + '%')
        AND (@StartDate IS NULL OR L.StartDate >= @StartDate)
        AND (@EndDate IS NULL OR L.StartDate < DATEADD(DAY, 1, @EndDate))
    ORDER BY
        CASE WHEN UPPER(@SortOrder) = 'ASC' THEN L.StartDate END ASC,
        CASE WHEN UPPER(@SortOrder) <> 'ASC' THEN L.StartDate END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- Source: Manager_Sp.sql
CREATE   PROCEDURE dbo.sp_Leave_RejectRequest
    @LeaveRequestId INT,
    @ManagerName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE L
    SET
        L.Status = 'Rejected',
        L.ApprovedBy = @ManagerName
    FROM LeaveRequests L
    INNER JOIN [User] U
        ON L.UserId = U.UserId
    WHERE
        L.LeaveRequestId = @LeaveRequestId
        AND U.ReportingManager = @ManagerName
        AND L.Status = 'Pending';

    IF @@ROWCOUNT = 0
    BEGIN
        SELECT 'Leave Request Not Found Or Already Processed' AS Message;
        RETURN;
    END

    SELECT 'Leave Request Rejected Successfully' AS Message;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Leave_ToggleLeaveTypeStatus
    @LeaveTypeId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM MasterLeaveTypes WHERE LeaveTypeId = @LeaveTypeId)
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END

    DECLARE @CurrentStatus NVARCHAR(20);
    DECLARE @NewStatus NVARCHAR(20);

    SELECT @CurrentStatus = ISNULL([Status], 'Active')
    FROM MasterLeaveTypes
    WHERE LeaveTypeId = @LeaveTypeId;

    IF @CurrentStatus = 'Active'
        SET @NewStatus = 'Inactive';
    ELSE
        SET @NewStatus = 'Active';

    UPDATE MasterLeaveTypes
    SET [Status] = @NewStatus
    WHERE LeaveTypeId = @LeaveTypeId;

    -- Linked DepartmentLeaves ka status bhi sync rahega
    UPDATE DepartmentLeaves
    SET [Status] = @NewStatus
    WHERE LeaveTypeId = @LeaveTypeId;

    SELECT 'Leave Type Status Updated To ' + @NewStatus AS Message;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Leave_UpdateLeaveType
    @LeaveTypeId INT,
    @LeaveType NVARCHAR(100),
    @Status NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    SET @LeaveType = LTRIM(RTRIM(@LeaveType));

    IF NOT EXISTS (SELECT 1 FROM MasterLeaveTypes WHERE LeaveTypeId = @LeaveTypeId)
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END

    IF @LeaveType IS NULL OR @LeaveType = ''
    BEGIN
        SELECT 'Please Enter Leave Type Name' AS Message;
        RETURN;
    END

    IF EXISTS (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LOWER(LTRIM(RTRIM(LeaveType))) = LOWER(@LeaveType)
          AND LeaveTypeId <> @LeaveTypeId
    )
    BEGIN
        SELECT 'Leave Type Already Exists' AS Message;
        RETURN;
    END

    UPDATE MasterLeaveTypes
    SET LeaveType = @LeaveType,
        [Status] = @Status
    WHERE LeaveTypeId = @LeaveTypeId;

    UPDATE DepartmentLeaves
    SET [Status] = @Status
    WHERE LeaveTypeId = @LeaveTypeId;

    SELECT 'Leave Settings Updated Successfully' AS Message;
END
GO

-- Source: Leave.sql
CREATE   PROCEDURE dbo.sp_Leave_UpdateLeaveTypeStatus
    @LeaveTypeId INT,
    @Status NVARCHAR(20)
AS
BEGIN
    IF @Status NOT IN ('Active', 'Inactive')
    BEGIN
        SELECT 'Invalid Status' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LeaveTypeId = @LeaveTypeId
    )
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM DepartmentLeaves
        WHERE LeaveTypeId = @LeaveTypeId
    )
    BEGIN
        UPDATE DepartmentLeaves
        SET Status = @Status
        WHERE LeaveTypeId = @LeaveTypeId;
    END
    ELSE
    BEGIN
        INSERT INTO DepartmentLeaves
        (
            DepartmentId,
            LeaveTypeId,
            LeavesCount,
            Status
        )
        SELECT
            DepartmentId,
            @LeaveTypeId,
            0,
            @Status
        FROM Departments;
    END

    SELECT 'Leave Type Status Updated Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_AddDeduction
    @DeductionTypeId INT,
    @DeductionPercentage DECIMAL(18,2),
    @DepartmentId INT,
    @DesignationId INT,
    @CreatedBy NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @DeductionPercentage < 0 OR @DeductionPercentage > 100
    BEGIN
        SELECT 'Percentage Must Be Between 0 And 100' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM DeductionType
        WHERE DeductionTypeId = @DeductionTypeId
    )
    BEGIN
        SELECT 'Deduction Type Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Departments
        WHERE DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Department Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Designations
        WHERE DesignationId = @DesignationId
          AND DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Designation Does Not Belong To Selected Department' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM Deduction
        WHERE DeductionTypeId = @DeductionTypeId
          AND DepartmentId = @DepartmentId
          AND DesignationId = @DesignationId
    )
    BEGIN
        SELECT 'This Deduction Rule Already Exists' AS Message;
        RETURN;
    END

    INSERT INTO Deduction
    (
        DeductionTypeId,
        DeductionPercentage,
        DepartmentId,
        DesignationId,
        CreatedAt,
        CreatedBy
    )
    VALUES
    (
        @DeductionTypeId,
        @DeductionPercentage,
        @DepartmentId,
        @DesignationId,
        SYSDATETIME(),
        @CreatedBy
    );

    SELECT 'Deduction Added Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_AddEmployeeSalary
    @UserId INT,
    @TotalSalary DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF @TotalSalary <= 0
    BEGIN
        SELECT 'Salary Must Be Greater Than Zero' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1
        FROM [User]
        WHERE UserId = @UserId
          AND DepartmentId IS NOT NULL
          AND DesignationtId IS NOT NULL
    )
    BEGIN
        SELECT 'Employee Not Found Or Department/Designation Missing' AS Message;
        RETURN;
    END

    DECLARE @TotalEarnings DECIMAL(18,2);
    DECLARE @TotalDeductions DECIMAL(18,2);
    DECLARE @NetSalary DECIMAL(18,2);
    DECLARE @SalaryId INT;

    -- Calculate total earnings
    SELECT
        @TotalEarnings = ISNULL(
            SUM(CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2))), 0
        )
    FROM [User] U
    INNER JOIN Earning E
        ON U.DepartmentId = E.DepartmentId
       AND U.DesignationtId = E.DesignationId
    WHERE U.UserId = @UserId;

    -- Calculate total deductions
    SELECT
        @TotalDeductions = ISNULL(
            SUM(CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2))), 0
        )
    FROM [User] U
    INNER JOIN Deduction D
        ON U.DepartmentId = D.DepartmentId
       AND U.DesignationtId = D.DesignationId
    WHERE U.UserId = @UserId;

    SET @NetSalary = @TotalSalary + @TotalEarnings - @TotalDeductions;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Save main salary
        INSERT INTO EmployeeSalaries
        (
            UserId,
            TotalSalary,
            NetSalary,
            CreatedDate
        )
        VALUES
        (
            @UserId,
            @TotalSalary,
            @NetSalary,
            SYSDATETIME()
        );

        SET @SalaryId = SCOPE_IDENTITY();

        -- Save all applicable earnings
        INSERT INTO EmployeeEarnings
        (
            SalaryId,
            UserId,
            EarningId,
            EarningAmount
        )
        SELECT
            @SalaryId,
            @UserId,
            E.EarningsId,
            CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2))
        FROM [User] U
        INNER JOIN Earning E
            ON U.DepartmentId = E.DepartmentId
           AND U.DesignationtId = E.DesignationId
        WHERE U.UserId = @UserId;

        -- Save all applicable deductions
        INSERT INTO EmployeeDeductions
        (
            SalaryId,
            UserId,
            DeductionId,
            DeductionAmount
        )
        SELECT
            @SalaryId,
            @UserId,
            D.DeductionId,
            CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2))
        FROM [User] U
        INNER JOIN Deduction D
            ON U.DepartmentId = D.DepartmentId
           AND U.DesignationtId = D.DesignationId
        WHERE U.UserId = @UserId;

        COMMIT TRANSACTION;

        SELECT
            'Employee Salary Added Successfully' AS Message,
            @SalaryId AS SalaryId,
            @TotalSalary AS TotalSalary,
            @TotalEarnings AS TotalEarnings,
            @TotalDeductions AS TotalDeductions,
            @NetSalary AS NetSalary;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_CalculateEmployeeSalary
    @UserId INT,
    @TotalSalary DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF @TotalSalary <= 0
    BEGIN
        SELECT 'Salary Must Be Greater Than Zero' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1
        FROM [User]
        WHERE UserId = @UserId
    )
    BEGIN
        SELECT 'Employee Not Found' AS Message;
        RETURN;
    END

    DECLARE @TotalEarnings DECIMAL(18,2);
    DECLARE @TotalDeductions DECIMAL(18,2);

    -- Result 1: Employee Earnings
    SELECT
        E.EarningsId AS EarningId,
        ET.EarningName,
        E.EarningsPercentage,
        CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2)) AS EarningAmount
    FROM [User] U
    INNER JOIN Earning E
        ON U.DepartmentId = E.DepartmentId
       AND U.DesignationtId = E.DesignationId
    INNER JOIN EarningType ET
        ON E.EarntypeId = ET.EarntypeId
    WHERE U.UserId = @UserId;

    -- Result 2: Employee Deductions
    SELECT
        D.DeductionId,
        DT.DeductionsName,
        D.DeductionPercentage,
        CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2)) AS DeductionAmount
    FROM [User] U
    INNER JOIN Deduction D
        ON U.DepartmentId = D.DepartmentId
       AND U.DesignationtId = D.DesignationId
    INNER JOIN DeductionType DT
        ON D.DeductionTypeId = DT.DeductionTypeId
    WHERE U.UserId = @UserId;

    -- Calculate Total Earnings
    SELECT
        @TotalEarnings = ISNULL(
            SUM(CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2))), 0
        )
    FROM [User] U
    INNER JOIN Earning E
        ON U.DepartmentId = E.DepartmentId
       AND U.DesignationtId = E.DesignationId
    WHERE U.UserId = @UserId;

    -- Calculate Total Deductions
    SELECT
        @TotalDeductions = ISNULL(
            SUM(CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2))), 0
        )
    FROM [User] U
    INNER JOIN Deduction D
        ON U.DepartmentId = D.DepartmentId
       AND U.DesignationtId = D.DesignationId
    WHERE U.UserId = @UserId;

    -- Result 3: Final Salary Summary
    SELECT
        @TotalSalary AS TotalSalary,
        @TotalEarnings AS TotalEarnings,
        @TotalDeductions AS TotalDeductions,
        @TotalSalary + @TotalEarnings - @TotalDeductions AS NetSalary;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_DeleteDeduction
    @DeductionId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM Deduction
        WHERE DeductionId = @DeductionId
    )
    BEGIN
        SELECT 'Deduction Rule Not Found' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM EmployeeDeductions
        WHERE DeductionId = @DeductionId
    )
    BEGIN
        SELECT 'Cannot Delete: Deduction Is Already Assigned To An Employee' AS Message;
        RETURN;
    END

    DELETE FROM Deduction
    WHERE DeductionId = @DeductionId;

    SELECT 'Deduction Deleted Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_DeleteEarning
    @EarningsId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM Earning
        WHERE EarningsId = @EarningsId
    )
    BEGIN
        SELECT 'Earning Rule Not Found' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM EmployeeEarnings
        WHERE EarningId = @EarningsId
    )
    BEGIN
        SELECT 'Cannot Delete: Earning Is Already Assigned To An Employee' AS Message;
        RETURN;
    END

    DELETE FROM Earning
    WHERE EarningsId = @EarningsId;

    SELECT 'Earning Deleted Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_DeleteEmployeeSalary
    @SalaryId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM EmployeeSalaries
        WHERE SalaryId = @SalaryId
    )
    BEGIN
        SELECT 'Employee Salary Not Found' AS Message;
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM EmployeeEarnings
        WHERE SalaryId = @SalaryId;

        DELETE FROM EmployeeDeductions
        WHERE SalaryId = @SalaryId;

        DELETE FROM EmployeeSalaries
        WHERE SalaryId = @SalaryId;

        COMMIT TRANSACTION;

        SELECT 'Employee Salary Deleted Successfully' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_DeletePayslip
    @PayslipId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM Payslips
        WHERE PayslipId = @PayslipId
    )
    BEGIN
        SELECT 'Payslip Not Found' AS Message;
        RETURN;
    END

    DELETE FROM Payslips
    WHERE PayslipId = @PayslipId;

    SELECT 'Payslip Record Deleted Successfully' AS Message;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Payroll_DeleteTransaction
    @PayslipId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM Payslips WHERE PayslipId = @PayslipId;

    IF @@ROWCOUNT > 0
        SELECT 'Payslip deleted successfully.' AS [Message];
    ELSE
        SELECT 'Payslip record not found.' AS [Message];
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GeneratePayslip
    @UserId INT,
    @Month NVARCHAR(30),
    @Year INT,
    @PayslipPath NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM [User]
        WHERE UserId = @UserId
    )
    BEGIN
        SELECT 'Employee Not Found' AS Message;
        RETURN;
    END

    IF @Month IS NULL OR LTRIM(RTRIM(@Month)) = ''
       OR @Year < 2000
       OR @PayslipPath IS NULL OR LTRIM(RTRIM(@PayslipPath)) = ''
    BEGIN
        SELECT 'Invalid Payslip Details' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM Payslips
        WHERE UserId = @UserId
          AND [Month] = @Month
          AND [Year] = @Year
    )
    BEGIN
        UPDATE Payslips
        SET
            PayslipPath = @PayslipPath,
            GeneratedOn = SYSDATETIME()
        WHERE UserId = @UserId
          AND [Month] = @Month
          AND [Year] = @Year;

        SELECT 'Payslip Updated Successfully' AS Message;
    END
    ELSE
    BEGIN
        INSERT INTO Payslips
        (
            UserId,
            [Month],
            [Year],
            PayslipPath,
            GeneratedOn
        )
        VALUES
        (
            @UserId,
            @Month,
            @Year,
            @PayslipPath,
            SYSDATETIME()
        );

        SELECT 'Payslip Generated Successfully' AS Message;
    END
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetDeductionTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DeductionTypeId, DeductionsName
    FROM DeductionType
    ORDER BY DeductionTypeId DESC;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetEarningTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT EarntypeId, EarningName
    FROM EarningType
    ORDER BY EarntypeId DESC;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetEmployeeDeductions
    @SalaryId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ED.EmployeeDeductionId,
        ED.SalaryId,
        ED.UserId,
        ED.DeductionId,
        DT.DeductionsName,
        D.DeductionPercentage,
        ED.DeductionAmount
    FROM EmployeeDeductions ED
    INNER JOIN Deduction D ON ED.DeductionId = D.DeductionId
    INNER JOIN DeductionType DT ON D.DeductionTypeId = DT.DeductionTypeId
    WHERE ED.SalaryId = @SalaryId
    ORDER BY ED.EmployeeDeductionId;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetEmployeeEarnings
    @SalaryId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        EE.EmployeeEarningId,
        EE.SalaryId,
        EE.UserId,
        EE.EarningId,
        ET.EarningName,
        E.EarningsPercentage,
        EE.EarningAmount
    FROM EmployeeEarnings EE
    INNER JOIN Earning E ON EE.EarningId = E.EarningsId
    INNER JOIN EarningType ET ON E.EarntypeId = ET.EarntypeId
    WHERE EE.SalaryId = @SalaryId
    ORDER BY EE.EmployeeEarningId;
END
GO

-- Source: Payroll and Payslip.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetEmployees
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        U.UserId,
        LTRIM(RTRIM(ISNULL(U.FirstName, '') + ' ' + ISNULL(U.LastName, ''))) AS EmployeeName,
        U.Email,
        U.PhoneNumber,
        U.DepartmentId,
        D.Name AS DepartmentName,
        U.DesignationtId AS DesignationId,
        DS.Name AS DesignationName
    FROM [User] U
    LEFT JOIN Role R ON U.RoleId = R.RoleId
    LEFT JOIN Departments D ON U.DepartmentId = D.DepartmentId
    LEFT JOIN Designations DS ON U.DesignationtId = DS.DesignationId
    ORDER BY U.UserId;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetEmployeeSalary
    @SalaryId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ES.SalaryId,
        ES.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        ES.TotalSalary,
        ES.NetSalary,
        ES.CreatedDate,
        ES.UpdatedDate
    FROM EmployeeSalaries ES
    INNER JOIN [User] U ON ES.UserId = U.UserId
    WHERE ES.SalaryId = @SalaryId;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetEmployeeSalaryList
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ES.SalaryId,
        U.UserId,
        'Emp ' + CAST(U.UserId AS VARCHAR(20)) AS EmployeeCode,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        U.Email,
        U.PhoneNumber,
        U.DateOfJoining,
        ES.TotalSalary,
        ES.NetSalary,
        ES.CreatedDate
    FROM EmployeeSalaries ES
    INNER JOIN [User] U ON ES.UserId = U.UserId
    WHERE
        (@StartDate IS NULL OR ES.CreatedDate >= @StartDate)
        AND (@EndDate IS NULL OR ES.CreatedDate < DATEADD(DAY, 1, @EndDate))
        AND
        (
            @Search IS NULL
            OR U.FirstName LIKE '%' + @Search + '%'
            OR U.LastName LIKE '%' + @Search + '%'
            OR U.Email LIKE '%' + @Search + '%'
        )
    ORDER BY ES.CreatedDate DESC;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetPayslipById
    @PayslipId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.PayslipId,
        P.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        U.Email,
        U.PhoneNumber,
        DP.Name AS DepartmentName,
        DS.Name AS DesignationName,
        P.[Month],
        P.[Year],
        P.PayslipPath,
        P.GeneratedOn
    FROM Payslips P
    INNER JOIN [User] U ON P.UserId = U.UserId
    LEFT JOIN Departments DP ON U.DepartmentId = DP.DepartmentId
    LEFT JOIN Designations DS ON U.DesignationtId = DS.DesignationId
    WHERE P.PayslipId = @PayslipId;
END
GO

-- Source: SQLQuery2.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetTransactionFilters
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT Name AS DepartmentName
    FROM Departments
    WHERE Name IS NOT NULL AND LTRIM(RTRIM(Name)) <> ''
    ORDER BY DepartmentName;

    SELECT DISTINCT Name AS DesignationName
    FROM Designations
    WHERE Name IS NOT NULL AND LTRIM(RTRIM(Name)) <> ''
    ORDER BY DesignationName;
END
GO

-- Source: Employee.sql
CREATE   PROCEDURE dbo.sp_Payroll_GetTransactionHistory
    @Month NVARCHAR(50) = NULL,
    @Year INT = NULL,
    @Department NVARCHAR(100) = NULL,
    @Designation NVARCHAR(100) = NULL,
    @DepartmentId INT = NULL,
    @DesignationId INT = NULL,
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.PayslipId,
        P.UserId,
        LTRIM(RTRIM(ISNULL(U.FirstName, '') + ' ' + ISNULL(U.LastName, ''))) AS EmployeeName,
        ISNULL(DS.Name, 'Software Developer') AS DesignationName,
        ISNULL(U.ProfilePicture, '') AS ProfilePicture,
        ISNULL(U.Email, '') AS Email,
        ISNULL(U.PhoneNumber, '') AS PhoneNumber,
        ISNULL(D.Name, '-') AS DepartmentName,
        ISNULL(P.GeneratedOn, GETDATE()) AS GeneratedDate,
        ISNULL(P.Month, '') AS [Month],
        ISNULL(P.[Year], YEAR(GETDATE())) AS [Year],
        ISNULL(ES.TotalSalary, 0) AS TotalSalary,
        ISNULL(ES.NetSalary, 0) AS NetSalary,
        ISNULL(P.PayslipPath, '') AS PayslipPath
    FROM Payslips P
    INNER JOIN [User] U ON P.UserId = U.UserId
    LEFT JOIN Departments D ON U.DepartmentId = D.DepartmentId
    LEFT JOIN Designations DS ON U.DesignationtId = DS.DesignationId
    OUTER APPLY (
        SELECT TOP 1 TotalSalary, NetSalary
        FROM EmployeeSalaries
        WHERE UserId = P.UserId
        ORDER BY SalaryId DESC
    ) ES
    WHERE (@Month IS NULL OR LTRIM(RTRIM(@Month)) = '' OR P.[Month] = LTRIM(RTRIM(@Month)))
      AND (@Year IS NULL OR P.[Year] = @Year)
      AND (@Department IS NULL OR LTRIM(RTRIM(@Department)) = '' OR ISNULL(D.Name, '-') = LTRIM(RTRIM(@Department)))
      AND (@Designation IS NULL OR LTRIM(RTRIM(@Designation)) = '' OR ISNULL(DS.Name, 'Software Developer') = LTRIM(RTRIM(@Designation)))
      AND (@DepartmentId IS NULL OR @DepartmentId = 0 OR U.DepartmentId = @DepartmentId)
      AND (@DesignationId IS NULL OR @DesignationId = 0 OR U.DesignationtId = @DesignationId)
      AND (@Search IS NULL OR LTRIM(RTRIM(@Search)) = '' OR
           U.FirstName LIKE '%' + LTRIM(RTRIM(@Search)) + '%' OR
           U.LastName LIKE '%' + LTRIM(RTRIM(@Search)) + '%' OR
           ISNULL(D.Name, '') LIKE '%' + LTRIM(RTRIM(@Search)) + '%' OR
           ISNULL(DS.Name, '') LIKE '%' + LTRIM(RTRIM(@Search)) + '%')
    ORDER BY P.PayslipId DESC;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_UpdateDeduction
    @DeductionId INT,
    @DeductionTypeId INT,
    @DeductionPercentage DECIMAL(18,2),
    @DepartmentId INT,
    @DesignationId INT,
    @ModifiedBy NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM Deduction
        WHERE DeductionId = @DeductionId
    )
    BEGIN
        SELECT 'Deduction Rule Not Found' AS Message;
        RETURN;
    END

    IF @DeductionPercentage < 0 OR @DeductionPercentage > 100
    BEGIN
        SELECT 'Percentage Must Be Between 0 And 100' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM DeductionType
        WHERE DeductionTypeId = @DeductionTypeId
    )
    BEGIN
        SELECT 'Deduction Type Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Designations
        WHERE DesignationId = @DesignationId
          AND DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Designation Does Not Belong To Selected Department' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM Deduction
        WHERE DeductionTypeId = @DeductionTypeId
          AND DepartmentId = @DepartmentId
          AND DesignationId = @DesignationId
          AND DeductionId <> @DeductionId
    )
    BEGIN
        SELECT 'This Deduction Rule Already Exists' AS Message;
        RETURN;
    END

    UPDATE Deduction
    SET
        DeductionTypeId = @DeductionTypeId,
        DeductionPercentage = @DeductionPercentage,
        DepartmentId = @DepartmentId,
        DesignationId = @DesignationId,
        ModifiedAt = SYSDATETIME(),
        ModifiedBy = @ModifiedBy
    WHERE DeductionId = @DeductionId;

    SELECT 'Deduction Updated Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_UpdateDeductionType
    @DeductionTypeId INT,
    @DeductionsName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SET @DeductionsName = LTRIM(RTRIM(@DeductionsName));

    IF NOT EXISTS
    (
        SELECT 1
        FROM DeductionType
        WHERE DeductionTypeId = @DeductionTypeId
    )
    BEGIN
        SELECT 'Deduction Type Not Found' AS Message;
        RETURN;
    END

    IF @DeductionsName IS NULL OR @DeductionsName = ''
    BEGIN
        SELECT 'Please Enter Deduction Name' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM DeductionType
        WHERE LOWER(DeductionsName) = LOWER(@DeductionsName)
          AND DeductionTypeId <> @DeductionTypeId
    )
    BEGIN
        SELECT 'Deduction Type Already Exists' AS Message;
        RETURN;
    END

    UPDATE DeductionType
    SET DeductionsName = @DeductionsName
    WHERE DeductionTypeId = @DeductionTypeId;

    SELECT 'Deduction Type Updated Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_Payroll_UpdateEarning
    @EarningsId INT,
    @EarntypeId INT,
    @EarningsPercentage DECIMAL(18,2),
    @DepartmentId INT,
    @DesignationId INT,
    @ModifiedBy NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM Earning
        WHERE EarningsId = @EarningsId
    )
    BEGIN
        SELECT 'Earning Rule Not Found' AS Message;
        RETURN;
    END

    IF @EarningsPercentage < 0 OR @EarningsPercentage > 100
    BEGIN
        SELECT 'Percentage Must Be Between 0 And 100' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM EarningType
        WHERE EarntypeId = @EarntypeId
    )
    BEGIN
        SELECT 'Earning Type Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS
    (
        SELECT 1 FROM Designations
        WHERE DesignationId = @DesignationId
          AND DepartmentId = @DepartmentId
    )
    BEGIN
        SELECT 'Designation Does Not Belong To Selected Department' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1 FROM Earning
        WHERE EarntypeId = @EarntypeId
          AND DepartmentId = @DepartmentId
          AND DesignationId = @DesignationId
          AND EarningsId <> @EarningsId
    )
    BEGIN
        SELECT 'This Earning Rule Already Exists' AS Message;
        RETURN;
    END

    UPDATE Earning
    SET
        EarntypeId = @EarntypeId,
        EarningsPercentage = @EarningsPercentage,
        DepartmentId = @DepartmentId,
        DesignationId = @DesignationId,
        ModifiedBy = @ModifiedBy,
        ModifiedAt = SYSDATETIME()
    WHERE EarningsId = @EarningsId;

    SELECT 'Earning Updated Successfully' AS Message;
END
GO

-- Source: Timesheet .sql
CREATE   PROCEDURE dbo.sp_Timesheet_ApproveSelected
    @TimesheetIds NVARCHAR(MAX),
    @ApprovedBy NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF @TimesheetIds IS NULL OR LTRIM(RTRIM(@TimesheetIds)) = ''
    BEGIN
        SELECT 'Please Select Timesheet' AS Message;
        RETURN;
    END

    UPDATE Timesheets
    SET
        Status = 'Approved',
        ApprovedBy = @ApprovedBy,
        ApprovedAt = GETDATE()

    WHERE TimesheetId IN
    (
        SELECT value
        FROM STRING_SPLIT(@TimesheetIds, ',')
    );

    SELECT 'Timesheet Approved Successfully' AS Message;
END
GO

CREATE   PROCEDURE dbo.sp_Timesheet_GetAdminList
    @Search NVARCHAR(100) = NULL,
    @Status NVARCHAR(30) = NULL,
    @ProjectId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 5
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        T.TimesheetId,
        T.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        U.ProfilePicture AS EmployeeImage,
        T.[Date] AS CreatedAt,
        P.ProjectName,
        T.WorkHours,
        T.Status,
        T.ProjectId,
        COUNT(*) OVER() AS TotalRecords

    FROM Timesheets T
    INNER JOIN [User] U ON T.UserId = U.UserId
    INNER JOIN AllProjects P ON T.ProjectId = P.ProjectId

    WHERE
        (@Search IS NULL OR P.ProjectName LIKE '%' + @Search + '%' OR (U.FirstName + ' ' + U.LastName) LIKE '%' + @Search + '%')
        AND (@Status IS NULL OR T.Status = @Status)
        AND (@ProjectId IS NULL OR T.ProjectId = @ProjectId)

    ORDER BY T.[Date] DESC

    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

CREATE   PROCEDURE dbo.sp_Timesheet_GetExportData
    @Search NVARCHAR(100) = NULL,
    @Status NVARCHAR(30) = NULL,
    @ProjectId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        T.TimesheetId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        T.[Date] AS CreatedAt,
        P.ProjectName,
        T.WorkHours,
        T.Status

    FROM Timesheets T
    INNER JOIN [User] U ON T.UserId = U.UserId
    INNER JOIN AllProjects P ON T.ProjectId = P.ProjectId

    WHERE
        (@Search IS NULL OR P.ProjectName LIKE '%' + @Search + '%')
        AND (@Status IS NULL OR T.Status = @Status OR @Status = 'All Status')
        AND (@ProjectId IS NULL OR T.ProjectId = @ProjectId)

    ORDER BY T.[Date] DESC;
END
GO

CREATE   PROCEDURE dbo.sp_Timesheet_GetManagerList
    @ManagerName NVARCHAR(100),
    @Search NVARCHAR(100) = NULL,
    @Status NVARCHAR(30) = NULL,
    @ProjectId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 5
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 SET @PageSize = 5;

    SELECT
        T.TimesheetId,
        T.UserId,
        T.ProjectId,  -- ADDED
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        T.[Date] AS CreatedAt,
        P.ProjectName,
        T.WorkHours,
        T.Status,
        COUNT(*) OVER() AS TotalRecords
    FROM Timesheets T
    INNER JOIN [User] U
        ON T.UserId = U.UserId
    INNER JOIN AllProjects P
        ON T.ProjectId = P.ProjectId
    WHERE
        U.ReportingManager = @ManagerName
        AND (@Search IS NULL OR P.ProjectName LIKE '%' + @Search + '%')
        AND (@Status IS NULL OR @Status = 'All Status' OR T.Status = @Status)
        AND (@ProjectId IS NULL OR T.ProjectId = @ProjectId)
    ORDER BY T.[Date] DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- Source: Manager_Sp.sql
CREATE   PROCEDURE dbo.sp_Timesheet_GetProjects
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ProjectId,
        ProjectName
    FROM AllProjects
    ORDER BY ProjectName;
END
GO

-- Source: Manager_Sp.sql
CREATE   PROCEDURE dbo.sp_Timesheet_ManagerApproveSelected
    @TimesheetIds NVARCHAR(MAX),
    @ManagerName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@TimesheetIds)), '') IS NULL
    BEGIN
        SELECT 'Please Select At Least One Timesheet' AS Message;
        RETURN;
    END

    UPDATE T
    SET
        T.Status = 'Approved',
        T.ApprovedBy = @ManagerName,
        T.ApprovedAt = SYSDATETIME()
    FROM Timesheets T
    INNER JOIN [User] U
        ON T.UserId = U.UserId
    WHERE
        U.ReportingManager = @ManagerName
        AND T.Status = 'Pending Approval'
        AND T.TimesheetId IN
        (
            SELECT TRY_CONVERT(INT, value)
            FROM STRING_SPLIT(@TimesheetIds, ',')
            WHERE TRY_CONVERT(INT, value) IS NOT NULL
        );

    SELECT CONCAT(@@ROWCOUNT, ' Timesheet(s) Approved') AS Message;
END
GO

-- Source: Manager_Sp.sql
CREATE   PROCEDURE dbo.sp_Timesheet_ManagerRejectSelected
    @TimesheetIds NVARCHAR(MAX),
    @ManagerName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@TimesheetIds)), '') IS NULL
    BEGIN
        SELECT 'Please Select At Least One Timesheet' AS Message;
        RETURN;
    END

    UPDATE T
    SET
        T.Status = 'Rejected',
        T.ApprovedBy = @ManagerName,
        T.ApprovedAt = SYSDATETIME()
    FROM Timesheets T
    INNER JOIN [User] U
        ON T.UserId = U.UserId
    WHERE
        U.ReportingManager = @ManagerName
        AND T.Status = 'Pending Approval'
        AND T.TimesheetId IN
        (
            SELECT TRY_CONVERT(INT, value)
            FROM STRING_SPLIT(@TimesheetIds, ',')
            WHERE TRY_CONVERT(INT, value) IS NOT NULL
        );

    SELECT CONCAT(@@ROWCOUNT, ' Timesheet(s) Rejected') AS Message;
END
GO

-- Source: Timesheet .sql
CREATE   PROCEDURE dbo.sp_Timesheet_RejectSelected
    @TimesheetIds NVARCHAR(MAX),
    @RejectedBy NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF @TimesheetIds IS NULL OR LTRIM(RTRIM(@TimesheetIds)) = ''
    BEGIN
        SELECT 'Please Select Timesheet' AS Message;
        RETURN;
    END

    UPDATE Timesheets
    SET
        Status = 'Rejected',
        ApprovedBy = @RejectedBy,
        ApprovedAt = GETDATE()

    WHERE TimesheetId IN
    (
        SELECT value
        FROM STRING_SPLIT(@TimesheetIds, ',')
    );

    SELECT 'Timesheet Rejected Successfully' AS Message;
END
GO

-- Source: Payroll.sql
CREATE   PROCEDURE dbo.sp_UpdateEarningType
    @EarningTypeId INT,
    @EarningName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SET @EarningName = LTRIM(RTRIM(@EarningName));

    IF NOT EXISTS
    (
        SELECT 1
        FROM EarningType
        WHERE EarntypeId = @EarningTypeId
    )
    BEGIN
        SELECT 'Earning Type Not Found' AS Message;
        RETURN;
    END

    IF @EarningName IS NULL OR @EarningName = ''
    BEGIN
        SELECT 'Please Enter Earning Name' AS Message;
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM EarningType
        WHERE LOWER(EarningName) = LOWER(@EarningName)
          AND EarntypeId <> @EarningTypeId
    )
    BEGIN
        SELECT 'Earning Type Already Exists' AS Message;
        RETURN;
    END

    UPDATE EarningType
    SET EarningName = @EarningName
    WHERE EarntypeId = @EarningTypeId;

    SELECT 'Earning Type Updated Successfully' AS Message;
END
GO

CREATE   PROC StartTicketWork
    @TicketId INT,
    @UserId INT
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET Status = 'In Progress', StartedDate = SYSDATETIME()
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'In Progress', @UserId, 'Work started')
END
GO

CREATE   PROC UpdateEmployeeDesignation
@UserID INT,
@DesignationTo NVARCHAR(100)
AS
BEGIN
    UPDATE [User] SET DesignationtId =(
        SELECT DesignationId
        FROM Designations
        WHERE Name = @DesignationTo
    )
    WHERE UserId = @UserID;
END
GO

CREATE   PROC UpdatePromotion
@PromotionId INT,
@UserID INT,
@DesignationFrom NVARCHAR(100),
@DesignationTo NVARCHAR(100),
@Date DATETIME2
AS
BEGIN
    UPDATE Promotion SET UserID = @UserID,DesignationFrom = @DesignationFrom,DesignationTo = @DesignationTo,Date = @Date
    WHERE PromotionId = @PromotionId
END
GO

CREATE   PROC UpdateResignation
    @ResignationId INT,
    @UserID INT,
    @DepartmentId INT,
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(500)
AS
BEGIN
    UPDATE Resignation
    SET UserID = @UserID,DepartmentId = @DepartmentId,NoticeDate = @NoticeDate,ResignDate = @ResignDate,Reason = @Reason
    WHERE ResignationId = @ResignationId
END
GO

CREATE   PROC UpdateTermination
    @TerminationId INT,
    @UserID INT,
    @TerminationType NVARCHAR(100),
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    UPDATE Termination
    SET UserID = @UserID,
        TerminationType = @TerminationType,
        NoticeDate = @NoticeDate,
        ResignDate = @ResignDate,
        Reason = @Reason
    WHERE TerminationId = @TerminationId
END
