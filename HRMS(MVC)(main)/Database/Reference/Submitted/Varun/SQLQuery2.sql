USE Pulse360_FinalDb;
GO

-- 1. Agar MasterLeaveTypes mein Status column nahi hai toh add kar lo
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID(N'[dbo].[MasterLeaveTypes]')
      AND name = 'Status'
)
BEGIN
    ALTER TABLE [dbo].[MasterLeaveTypes]
    ADD [Status] NVARCHAR(20) NOT NULL CONSTRAINT DF_MasterLeaveTypes_Status DEFAULT ('Active');
END
GO

-- 2. Get All Leave Types
CREATE OR ALTER PROCEDURE sp_Leave_GetLeaveTypes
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

-- 3. Add Leave Type
CREATE OR ALTER PROCEDURE sp_Leave_AddLeaveType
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

-- 4. Delete Leave Type
CREATE OR ALTER PROCEDURE sp_Leave_DeleteLeaveType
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


USE Pulse360_FinalDb;
GO

-- Get All Department Leave Details (Admin List ke liye)
CREATE OR ALTER PROCEDURE sp_Leave_GetAllDepartmentLeaveDetails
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

USE Pulse360_FinalDb;
GO

-- 1. Toggle Leave Type Status (Switch ON/OFF par chalega)
CREATE OR ALTER PROCEDURE sp_Leave_ToggleLeaveTypeStatus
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

-- 2. Update Leave Type Name & Status (Settings Gear Modal se save karne ke liye)
CREATE OR ALTER PROCEDURE sp_Leave_UpdateLeaveType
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


USE Pulse360_FinalDb;
GO

CREATE OR ALTER PROCEDURE sp_Payroll_GetTransactionHistory
    @Month NVARCHAR(50) = NULL,
    @Year INT = NULL,
    @Department NVARCHAR(100) = NULL,
    @Designation NVARCHAR(100) = NULL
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
    WHERE (@Month IS NULL OR @Month = '' OR P.[Month] = @Month)
      AND (@Year IS NULL OR P.[Year] = @Year)
      AND (@Department IS NULL OR @Department = '' OR ISNULL(D.Name, '-') = @Department)
      AND (@Designation IS NULL OR @Designation = '' OR ISNULL(DS.Name, 'Software Developer') = @Designation)
    ORDER BY P.PayslipId DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_Payroll_GetTransactionFilters
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT Name AS DepartmentName
    FROM Departments
    WHERE Name IS NOT NULL AND LTRIM(RTRIM(Name)) <> ''
    ORDER BY Name;

    SELECT DISTINCT Name AS DesignationName
    FROM Designations
    WHERE Name IS NOT NULL AND LTRIM(RTRIM(Name)) <> ''
    ORDER BY Name;
END
GO

CREATE OR ALTER PROCEDURE sp_Payroll_DeleteTransaction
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

USE Pulse360_FinalDb;
GO

CREATE OR ALTER PROCEDURE sp_Payroll_GetTransactionFilters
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