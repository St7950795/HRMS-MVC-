USE [Pulse360_FinalDb];

ALTER PROCEDURE dbo.GetProjectList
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
    FROM dbo.AllProjects AS 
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

EXEC dbo.GetProjectList;

    



EXEC sys.sp_helptext N'dbo.GetProjectList';

EXEC sys.sp_help N'dbo.AllProjects';

EXEC sys.sp_help N'dbo.AllProjects';



--For Adding projects
CREATE OR ALTER PROCEDURE dbo.AddProject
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

--ADD project: EMP list Dropdown

CREATE OR ALTER PROCEDURE dbo.GetProjectTeamOptions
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



--SQL query for Edit and Delete

CREATE OR ALTER PROCEDURE dbo.GetProjectForEdit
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


CREATE OR ALTER PROCEDURE dbo.DeleteProject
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


EXEC sys.sp_help N'dbo.ProjectsUser';

EXEC sys.sp_help N'dbo.User';

SELECT
    s.name AS SchemaName,
    t.name AS TableName,
    c.name AS ColumnName,
    TYPE_NAME(c.user_type_id) AS DataType
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
JOIN sys.columns AS c ON c.object_id = t.object_id
WHERE t.object_id = OBJECT_ID(N'dbo.[User]')
   OR c.name LIKE '%photo%'
   OR c.name LIKE '%image%'
   OR c.name LIKE '%avatar%'
   OR c.name LIKE '%picture%'
   OR c.name LIKE '%profile%'
ORDER BY
    CASE WHEN t.object_id = OBJECT_ID(N'dbo.[User]') THEN 0 ELSE 1 END,
    s.name, t.name, c.column_id;

    SELECT pu.UsersUserId, u.FirstName, u.LastName
FROM dbo.ProjectsUser AS pu
JOIN dbo.[User] AS u ON u.UserId = pu.UsersUserId
WHERE pu.ProjectsProjectId = 27;


SELECT name
FROM sys.parameters
WHERE object_id = OBJECT_ID(N'dbo.AddProject')
  AND name = N'@TeamMembers';







