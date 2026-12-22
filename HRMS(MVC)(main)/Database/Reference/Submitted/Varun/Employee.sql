

-- 1. Get Today's Attendance
CREATE OR ALTER PROCEDURE sp_Employee_GetTodayAttendance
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


-- 2. Employee Check-In
CREATE OR ALTER PROCEDURE sp_Employee_CheckIn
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
            0
        );
    END

    SELECT 'Check-In Successful' AS Message;
END
GO


-- 3. Employee Check-Out
CREATE OR ALTER PROCEDURE sp_Employee_CheckOut
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Attendance
    SET CheckOut = GETDATE()
    WHERE UserId = @UserId
      AND [Date] >= CAST(GETDATE() AS DATE)
      AND [Date] < DATEADD(DAY, 1, CAST(GETDATE() AS DATE))
      AND CheckIn IS NOT NULL
      AND CheckOut IS NULL;

    IF @@ROWCOUNT = 0
    BEGIN
        SELECT 'Check-In Not Found Or Already Checked Out' AS Message;
        RETURN;
    END

    SELECT 'Check-Out Successful' AS Message;
END
GO


-- 4. Employee Attendance Dashboard
CREATE OR ALTER PROCEDURE sp_Employee_GetAttendanceDashboard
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


-- 5. Employee Daily Attendance Timeline
CREATE OR ALTER PROCEDURE sp_Employee_GetAttendanceTimeline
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


-- 6. Employee Attendance History
CREATE OR ALTER PROCEDURE sp_Employee_GetAttendanceHistory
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


-- 7. Employee Attendance Export
CREATE OR ALTER PROCEDURE sp_Employee_GetAttendanceExport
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


-- =============================================
-- SECTION 2: EMPLOYEE TIMESHEET PROCEDURES
-- =============================================

-- 8. Employee Timesheet List
CREATE OR ALTER PROCEDURE sp_Employee_GetTimesheetList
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
        T.CreatedAt,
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
                AND T.CreatedAt >= DATEADD(DAY, -6, CAST(GETDATE() AS DATE)))
            OR (@Period = 'Monthly'
                AND MONTH(T.CreatedAt) = MONTH(GETDATE())
                AND YEAR(T.CreatedAt) = YEAR(GETDATE()))
        )
    ORDER BY
        CASE WHEN UPPER(@SortOrder) = 'ASC' THEN T.CreatedAt END ASC,
        CASE WHEN UPPER(@SortOrder) <> 'ASC' THEN T.CreatedAt END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO


-- 9. Employee Add Timesheet
CREATE OR ALTER PROCEDURE sp_Employee_AddTimesheet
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
        CreatedAt,
        WorkHours,
        [Status]
    )
    VALUES
    (
        @UserId,
        @ProjectId,
        @WorkDate,
        @WorkHours,
        'Draft'
    );

    SELECT 'Timesheet Added Successfully' AS Message;
END
GO


-- 10. Employee Send Selected Timesheets For Approval
CREATE OR ALTER PROCEDURE sp_Employee_SendTimesheetForApproval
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


-- 11. Employee Timesheet Export
CREATE OR ALTER PROCEDURE sp_Employee_GetTimesheetExport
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
        T.CreatedAt,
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
                AND T.CreatedAt >= DATEADD(DAY, -6, CAST(GETDATE() AS DATE)))
            OR (@Period = 'Monthly'
                AND MONTH(T.CreatedAt) = MONTH(GETDATE())
                AND YEAR(T.CreatedAt) = YEAR(GETDATE()))
        )
    ORDER BY T.CreatedAt DESC;
END
GO


-- =============================================
-- SECTION 3: EMPLOYEE LEAVE PROCEDURES (ACTIVE)
-- =============================================

-- 12. Get Employee Leave Summary Cards
CREATE OR ALTER PROCEDURE sp_EmployeeLeave_GetSummary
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
    INNER JOIN DepartmentLeaves DL
        ON LB.DepartmentLeavesId = DL.DepartmentLeavesId
    WHERE
        LB.UserId = @UserId
        AND DL.Status = 'Active'
    GROUP BY
        M.LeaveTypeId,
        M.LeaveType
    ORDER BY M.LeaveTypeId;
END
GO


-- 13. Get Employee Leave Request History
CREATE OR ALTER PROCEDURE sp_EmployeeLeave_GetRequests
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


-- 14. Get Employee Eligible Leave Types (For Dropdown)
CREATE OR ALTER PROCEDURE sp_EmployeeLeave_GetTypes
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


-- 15. Apply Employee Leave (Complete Validation + Pending Leaves Check)
CREATE OR ALTER PROCEDURE sp_EmployeeLeave_Apply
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

CREATE OR ALTER PROCEDURE sp_Employee_CheckOut
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Now DATETIME = GETDATE();
    DECLARE @AttendanceId INT;
    DECLARE @CheckIn DATETIME;

    SELECT TOP 1
        @AttendanceId = AttendanceId,
        @CheckIn = CheckIn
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

    DECLARE @WorkedHrs DECIMAL(9,2) = ROUND(DATEDIFF(MINUTE, @CheckIn, @Now) / 60.0, 2);
    IF @WorkedHrs < 0 SET @WorkedHrs = 0;

    DECLARE @BreakHrs DECIMAL(9,2) = CASE WHEN @WorkedHrs >= 4 THEN 0.50 ELSE 0 END;
    DECLARE @ProdHrs DECIMAL(9,2) = CASE WHEN @WorkedHrs > @BreakHrs THEN ROUND(@WorkedHrs - @BreakHrs, 2) ELSE 0 END;

    UPDATE Attendance
    SET
        CheckOut = @Now,
        WorkingHours = @WorkedHrs,
        BreakHours = @BreakHrs,
        ProductionHours = @ProdHrs,
        [Status] = 'Present'
    WHERE AttendanceId = @AttendanceId;

    SELECT 'Check-Out Successful' AS Message;
END
GO

-- Employee Summary + Today's CheckIn/CheckOut + Name
CREATE OR ALTER PROCEDURE sp_Employee_GetAttendanceSummary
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
    DECLARE @TodayStatus NVARCHAR(30) = 'Not Checked In';

    SELECT
        @TodayProd = ISNULL(SUM(ProductionHours), 0),
        @TodayWork = ISNULL(SUM(WorkingHours), 0),
        @TodayBreak = ISNULL(SUM(BreakHours), 0),
        @TodayCheckIn = MAX(CheckIn),
        @TodayCheckOut = MAX(CheckOut),
        @TodayStatus = ISNULL(MAX([Status]), 'Not Checked In')
    FROM Attendance
    WHERE UserId = @UserId
      AND CAST([Date] AS DATE) = @Today;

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
        @TodayStatus AS TodayStatus;
END
GO



USE Pulse360_FinalDb;
GO

CREATE OR ALTER PROCEDURE sp_Employee_GetDepartmentLeaveDetails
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

USE Pulse360_FinalDb;
GO

CREATE OR ALTER PROCEDURE sp_Payroll_GetTransactionHistory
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
        ISNULL(P.GeneratedOn, GETDATE()) AS GeneratedOn,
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