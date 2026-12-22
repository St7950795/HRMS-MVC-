CREATE OR ALTER PROCEDURE sp_Attendance_GetAdminList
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

--Attendance_GetAdminDashboard

CREATE OR ALTER PROCEDURE sp_GetAdmin_Dashboard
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

--Get Department--
CREATE OR ALTER PROCEDURE sp_GetDepartment
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentId, Name
    FROM Departments
    ORDER BY Name;
END
GO

--  Designation dropdown by Department
CREATE OR ALTER PROCEDURE sp_GetDesignationByDepartment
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

--to Get attendence record on edit page 
CREATE OR ALTER PROCEDURE sp_GetAttendence
    @attendId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM Attendance
    WHERE AttendanceId = @attendId;
END
GO

--Admin edited attendance save karega
CREATE OR ALTER PROCEDURE sp_EditAttendence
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

--Get Data to export 
CREATE OR ALTER PROCEDURE sp_Attendance_GetListtoExport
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


---Attendance Report all data 
CREATE OR ALTER PROCEDURE sp_Attendance_GetReportData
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

--Attendance report par date, status aur search filter
CREATE OR ALTER PROCEDURE sp_Attendance_GetFilteredReportData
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

--Attendance Report PDF aur Excel export.
CREATE OR ALTER PROCEDURE sp_Attendance_GetReportExportData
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


--Timesheet Admin List
CREATE OR ALTER PROCEDURE sp_Timesheet_GetAdminList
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
        U.FirstName + ' ' + U.LastName AS EmployeeName,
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
        (@Search IS NULL OR P.ProjectName LIKE '%' + @Search + '%')
        AND (@Status IS NULL OR @Status = 'All Status' OR T.Status = @Status)
        AND (@ProjectId IS NULL OR T.ProjectId = @ProjectId)
    ORDER BY T.CreatedAt DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

--  Project Dropdown
CREATE OR ALTER PROCEDURE sp_Timesheet_GetProjects
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ProjectId, ProjectName
    FROM AllProjects
    ORDER BY ProjectName;
END
GO

--  Approve Selected Timesheets
-- @TimesheetIds example: '1,2,3'
CREATE OR ALTER PROCEDURE sp_Timesheet_ApproveSelected
    @TimesheetIds NVARCHAR(MAX),
    @ApprovedBy NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@TimesheetIds)), '') IS NULL
    BEGIN
        SELECT 'Please Select At Least One Timesheet' AS Message;
        RETURN;
    END

    UPDATE Timesheets
    SET
        [Status] = 'Approved',
        ApprovedBy = @ApprovedBy,
        ApprovedAt = SYSDATETIME()
    WHERE TimesheetId IN
    (
        SELECT TRY_CONVERT(INT, value)
        FROM STRING_SPLIT(@TimesheetIds, ',')
        WHERE TRY_CONVERT(INT, value) IS NOT NULL
    );

    SELECT CONCAT(@@ROWCOUNT, ' Timesheet Record(s) Approved') AS Message;
END
GO

--  Reject Selected Timesheets
CREATE OR ALTER PROCEDURE sp_Timesheet_RejectSelected
    @TimesheetIds NVARCHAR(MAX),
    @RejectedBy NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@TimesheetIds)), '') IS NULL
    BEGIN
        SELECT 'Please Select At Least One Timesheet' AS Message;
        RETURN;
    END

    UPDATE Timesheets
    SET
        [Status] = 'Rejected',
        ApprovedBy = @RejectedBy,
        ApprovedAt = SYSDATETIME()
    WHERE TimesheetId IN
    (
        SELECT TRY_CONVERT(INT, value)
        FROM STRING_SPLIT(@TimesheetIds, ',')
        WHERE TRY_CONVERT(INT, value) IS NOT NULL
    );

    SELECT CONCAT(@@ROWCOUNT, ' Timesheet Record(s) Rejected') AS Message;
END
GO

-- Timesheet Export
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
        AND (@Status IS NULL OR @Status = 'All Status' OR T.Status = @Status)
        AND (@ProjectId IS NULL OR T.ProjectId = @ProjectId)
    ORDER BY T.CreatedAt DESC;
END
GO

USE Pulse360_FinalDb;
GO


CREATE OR ALTER PROCEDURE sp_Employee_GetDepartmentLeaveDetails
    @UserId INT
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
    FROM [User] U
    INNER JOIN DepartmentLeaves DL
        ON U.DepartmentId = DL.DepartmentId
    INNER JOIN Departments D
        ON DL.DepartmentId = D.DepartmentId
    INNER JOIN MasterLeaveTypes M
        ON DL.LeaveTypeId = M.LeaveTypeId
    WHERE U.UserId = @UserId
    ORDER BY DL.DepartmentLeavesId DESC;
END
GO
