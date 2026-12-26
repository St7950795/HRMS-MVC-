CREATE OR ALTER PROCEDURE sp_Leave_GetLeaveTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        LeaveTypeId,
        LeaveType
    FROM MasterLeaveTypes
    ORDER BY LeaveTypeId DESC;
END
GO

--Get manager Leave Request 
CREATE OR ALTER PROCEDURE sp_Leave_GetManagerLeaveRequests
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

--Approve Leave Request
CREATE OR ALTER PROCEDURE sp_Leave_ApproveRequest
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

--Reject Leave Request
CREATE OR ALTER PROCEDURE sp_Leave_RejectRequest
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


-- Get Manager Timesheets
CREATE OR ALTER PROCEDURE sp_Timesheet_GetManagerList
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
        T.CreatedAt,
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
    ORDER BY T.CreatedAt DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

--Get Projects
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
CREATE OR ALTER PROCEDURE sp_Timesheet_ManagerApproveSelected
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

--Reject Selected Timesheets
CREATE OR ALTER PROCEDURE sp_Timesheet_ManagerRejectSelected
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

--Get Department Leave Details
CREATE OR ALTER PROCEDURE sp_Leave_GetDepartmentLeaveDetails
    @DepartmentId INT,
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
        DL.DepartmentId = @DepartmentId
        AND (@Search IS NULL OR
             D.Name LIKE '%' + @Search + '%' OR
             M.LeaveType LIKE '%' + @Search + '%')
    ORDER BY D.Name;
END
GO

--Delete Department Leave Allocation
CREATE OR ALTER PROCEDURE sp_Leave_DeleteDepartmentLeave
    @DepartmentLeavesId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM DepartmentLeaves
        WHERE DepartmentLeavesId = @DepartmentLeavesId
    )
    BEGIN
        SELECT 'Department Leave Record Not Found' AS Message;
        RETURN;
    END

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

    SELECT 'Department Leave Deleted Successfully' AS Message;
END
GO





SELECT
    U.UserId,
    U.FirstName,
    U.LastName,
    U.ReportingManager,
    L.LeaveRequestId,
    L.LeaveTypeId,
    L.StartDate,
    L.EndDate,
    L.Reason,
    L.NumberOfDays,
    L.Status,
    L.ApprovedBy
FROM LeaveRequests L
INNER JOIN [User] U ON L.UserId = U.UserId
WHERE U.ReportingManager = 'Krish';



SELECT
    DepartmentLeavesId,
    DepartmentId,
    LeaveTypeId,
    LeavesCount,
    Status
FROM DepartmentLeaves;

EXEC sp_Leave_GetDepartmentLeaveDetails
    @DepartmentId = 25,
    @Search = '';








