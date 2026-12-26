-- Install in the working Pulse360 database. Original submissions are in Sql/Submitted/Varun.
-- Procedure definitions are deduplicated. No submitted sample commands are run.

IF COL_LENGTH(N'dbo.MasterLeaveTypes', N'Status') IS NULL
    ALTER TABLE dbo.MasterLeaveTypes ADD [Status] nvarchar(20) NOT NULL
        CONSTRAINT DF_MasterLeaveTypes_Status DEFAULT (N'Active');
GO

-- Pending leave requests must be able to store a missing approver.
IF COLUMNPROPERTY(OBJECT_ID(N'dbo.LeaveRequests'), N'ApprovedBy', 'AllowsNull') = 0
BEGIN
    IF NOT EXISTS
    (
        SELECT 1 FROM sys.columns
        WHERE object_id = OBJECT_ID(N'dbo.LeaveRequests') AND name = N'ApprovedBy'
          AND system_type_id = TYPE_ID(N'nvarchar') AND max_length = -1
    )
        THROW 51010, 'Review the LeaveRequests.ApprovedBy column type before installation.', 1;

    ALTER TABLE dbo.LeaveRequests ALTER COLUMN ApprovedBy nvarchar(max) NULL;
END;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Source: Payroll.sql
CREATE OR ALTER PROCEDURE dbo.sp_AddDeductionType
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
CREATE OR ALTER PROCEDURE dbo.sp_AddEarning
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
CREATE OR ALTER PROCEDURE dbo.sp_AddEarningType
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
CREATE OR ALTER PROCEDURE dbo.sp_AddLeaveType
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
CREATE OR ALTER PROCEDURE dbo.sp_Attendance_GetAdminList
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
CREATE OR ALTER PROCEDURE dbo.sp_Attendance_GetFilteredReportData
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
CREATE OR ALTER PROCEDURE dbo.sp_Attendance_GetListtoExport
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
CREATE OR ALTER PROCEDURE dbo.sp_Attendance_GetReportData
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
CREATE OR ALTER PROCEDURE dbo.sp_Attendance_GetReportExportData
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
CREATE OR ALTER PROCEDURE dbo.sp_DeleteDeductionType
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
CREATE OR ALTER PROCEDURE dbo.sp_DeleteEarningType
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
CREATE OR ALTER PROCEDURE dbo.sp_EditAttendence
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

-- Source: Employee.sql
IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID(N'dbo.Timesheets') AND name = 'WorkHours' AND system_type_id = TYPE_ID(N'int')
)
    ALTER TABLE dbo.Timesheets ALTER COLUMN WorkHours DECIMAL(12,2) NOT NULL;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Employee_AddTimesheet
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

-- Source: Employee.sql
CREATE OR ALTER PROCEDURE dbo.sp_Employee_CheckIn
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

-- Source: Employee.sql
CREATE OR ALTER PROCEDURE dbo.sp_Employee_PunchLunch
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

CREATE OR ALTER PROCEDURE dbo.sp_Employee_CheckOut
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
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetAttendanceDashboard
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
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetAttendanceExport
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
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetAttendanceHistory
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

-- Source: Employee.sql
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetAttendanceSummary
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
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetAttendanceTimeline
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
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetDepartmentLeaveDetails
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

-- Source: Employee.sql
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetTimesheetExport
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

-- Source: Employee.sql
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetTimesheetList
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
CREATE OR ALTER PROCEDURE dbo.sp_Employee_GetTodayAttendance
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

-- Source: Employee.sql
CREATE OR ALTER PROCEDURE dbo.sp_Employee_SendTimesheetForApproval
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
CREATE OR ALTER PROCEDURE dbo.sp_EmployeeLeave_Apply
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
CREATE OR ALTER PROCEDURE dbo.sp_EmployeeLeave_GetRequests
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
CREATE OR ALTER PROCEDURE dbo.sp_EmployeeLeave_GetSummary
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
CREATE OR ALTER PROCEDURE dbo.sp_EmployeeLeave_GetTypes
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
CREATE OR ALTER PROCEDURE dbo.sp_GetAdmin_Dashboard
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
CREATE OR ALTER PROCEDURE dbo.sp_GetAttendence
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
CREATE OR ALTER PROCEDURE dbo.sp_GetDeductions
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
CREATE OR ALTER PROCEDURE dbo.sp_GetDepartment
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentId, Name
    FROM Departments
    ORDER BY Name;
END
GO

-- Source: AdminAttendance.sql
CREATE OR ALTER PROCEDURE dbo.sp_GetDesignationByDepartment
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
CREATE OR ALTER PROCEDURE dbo.sp_GetEarnings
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_AddLeaveType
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

-- Source: Allocate Leaves Department-wise.sql
CREATE OR ALTER PROCEDURE dbo.sp_Leave_AllocateDepartmentLeaves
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_ApproveRequest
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_DeleteDepartmentLeave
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_DeleteLeaveType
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_GetAllDepartmentLeaveDetails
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_GetDepartmentLeaveDetails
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_GetDepartments
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentId, Name
    FROM Departments
    ORDER BY Name;
END
GO

-- Source: SQLQuery2.sql
CREATE OR ALTER PROCEDURE dbo.sp_Leave_GetLeaveTypes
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_GetManagerLeaveRequests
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_RejectRequest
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_ToggleLeaveTypeStatus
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_UpdateLeaveType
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
CREATE OR ALTER PROCEDURE dbo.sp_Leave_UpdateLeaveTypeStatus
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_AddDeduction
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_AddEmployeeSalary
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_CalculateEmployeeSalary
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_DeleteDeduction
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_DeleteEarning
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_DeleteEmployeeSalary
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_DeletePayslip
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_DeleteTransaction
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GeneratePayslip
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetDeductionTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DeductionTypeId, DeductionsName
    FROM DeductionType
    ORDER BY DeductionTypeId DESC;
END
GO

-- Source: Payroll.sql
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetEarningTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT EarntypeId, EarningName
    FROM EarningType
    ORDER BY EarntypeId DESC;
END
GO

-- Source: Payroll.sql
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetEmployeeDeductions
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetEmployeeEarnings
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetEmployees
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetEmployeeSalary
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetEmployeeSalaryList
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetPayslipById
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetTransactionFilters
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_GetTransactionHistory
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_UpdateDeduction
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_UpdateDeductionType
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
CREATE OR ALTER PROCEDURE dbo.sp_Payroll_UpdateEarning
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
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_ApproveSelected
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

-- Source: Timesheet .sql
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_GetAdminList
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

-- Source: Timesheet .sql
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_GetExportData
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

-- Source: Manager_Sp.sql
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_GetManagerList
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
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_GetProjects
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
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_ManagerApproveSelected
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
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_ManagerRejectSelected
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
CREATE OR ALTER PROCEDURE dbo.sp_Timesheet_RejectSelected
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
CREATE OR ALTER PROCEDURE dbo.sp_UpdateEarningType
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
