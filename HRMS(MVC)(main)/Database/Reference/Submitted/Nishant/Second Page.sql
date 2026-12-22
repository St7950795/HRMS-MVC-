  --For Task..

CREATE OR ALTER PROCEDURE dbo.GetTasks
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


EXEC dbo.GetTasks;




CREATE OR ALTER PROCEDURE dbo.AllTaks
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
  
  exec dbo.AllTaks



CREATE OR ALTER PROCEDURE dbo.AddTask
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

exec dbo.AddTask
    @ProjectId = 15,
    @Title = N'Test Hospital Task',
    @Description = N'Check the task creation flow',
    @Status = N'Pending',
    @Priority = N'High',
    @Deadline = '2026-12-31',
    @FilePath = N'/uploads/test.pdf';



  select * from Task
  select * from TaskBoards
  select * from AllProjects





CREATE OR ALTER PROCEDURE dbo.SaveTaskBoardProgress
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

CREATE OR ALTER PROCEDURE dbo.GetActiveTaskBoardProjects
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ProjectId, ProjectName
    FROM dbo.AllProjects
    WHERE Status = 'Active'
    ORDER BY ProjectName, ProjectId;
END;

    exec dbo.GetActiveTaskBoardProjects


GO

CREATE OR ALTER PROCEDURE dbo.SaveTaskBoardProgress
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

SELECT
    session_id,
    wait_type,
    blocking_session_id
FROM sys.dm_exec_requests
WHERE database_id = DB_ID(N'Pulse360_FinalDb')
  AND session_id <> @@SPID;
