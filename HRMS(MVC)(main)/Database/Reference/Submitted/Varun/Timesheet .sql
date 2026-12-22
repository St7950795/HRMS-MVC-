CREATE OR ALTER PROCEDURE sp_Timesheet_GetAdminList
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
        T.CreatedAt,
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

    ORDER BY T.CreatedAt DESC

    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO
--Project Dropdown
CREATE OR ALTER PROCEDURE sp_Timesheet_GetProjects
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

--Approve Selected Timesheets
CREATE OR ALTER PROCEDURE sp_Timesheet_ApproveSelected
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

--Reject Selected Timesheets
CREATE OR ALTER PROCEDURE sp_Timesheet_RejectSelected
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

--Timesheet Export
CREATE OR ALTER PROCEDURE sp_Timesheet_GetExportData
    @Search NVARCHAR(100) = NULL,
    @Status NVARCHAR(30) = NULL,
    @ProjectId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        T.TimesheetId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        T.CreatedAt,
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

    ORDER BY T.CreatedAt DESC;
END
GO


            
