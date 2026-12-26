-- 1. Get Leave Types
CREATE OR ALTER PROCEDURE sp_Leave_GetLeaveTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        M.LeaveTypeId,
        M.LeaveType,
        ISNULL(MAX(D.Status), 'Active') AS Status
    FROM MasterLeaveTypes M
    LEFT JOIN DepartmentLeaves D ON M.LeaveTypeId = D.LeaveTypeId
    GROUP BY M.LeaveTypeId, M.LeaveType
    ORDER BY M.LeaveTypeId DESC;
END;
GO


-- 2. Add Leave Type
CREATE OR ALTER PROCEDURE sp_AddLeaveType
    @leavetype VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LeaveType = @leavetype
    )
    BEGIN
        SELECT 'Leave Type Already Exists' AS msg;
    END

    INSERT INTO MasterLeaveTypes (LeaveType)
    VALUES (@leavetype);

    SELECT 'Leave Type Added Successfully' AS Message;
END
GO


-- 3. Delete Leave Type
CREATE OR ALTER PROCEDURE sp_Leave_DeleteLeaveType
    @LeaveTypeId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM MasterLeaveTypes
        WHERE LeaveTypeId = @LeaveTypeId
    )
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END;

    BEGIN
        DELETE FROM MasterLeaveTypes
        WHERE LeaveTypeId = @LeaveTypeId;

        SELECT 'Leave Type Deleted Successfully' AS Message;
    END
END
GO


-- 4. Get Departments
CREATE OR ALTER PROCEDURE sp_Leave_GetDepartments
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DepartmentId, Name
    FROM Departments
    ORDER BY Name;
END
GO


-- 5. Allocate Department Leaves
CREATE OR ALTER PROCEDURE sp_Leave_AllocateDepartmentLeaves
    @DepartmentId INT,
    @LeaveTypeId INT,
    @LeavesCount INT
AS
BEGIN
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

    DECLARE @DepartmentLeavesId INT;

    SELECT @DepartmentLeavesId = DepartmentLeavesId
    FROM DepartmentLeaves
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

    UPDATE LeaveBalances
    SET TotalLeaves = TotalLeaves + @LeavesCount
    WHERE LeaveTypeId = @LeaveTypeId
      AND UserId IN
      (
          SELECT UserId
          FROM [User]
          WHERE DepartmentId = @DepartmentId
      );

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

    SELECT 'Department Leave Allocated Successfully' AS Message;
END
GO


-- 6. Get Department Leave Details
CREATE OR ALTER PROCEDURE sp_Leave_GetDepartmentLeaveDetails
    @DepartmentId INT = NULL
AS
BEGIN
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
        @DepartmentId IS NULL
        OR DL.DepartmentId = @DepartmentId
    ORDER BY D.Name;
END
GO


-- 7. Delete Department Leave
CREATE OR ALTER PROCEDURE sp_Leave_DeleteDepartmentLeave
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


-- 8. Update Leave Type Status
CREATE OR ALTER PROCEDURE sp_Leave_UpdateLeaveTypeStatus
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


-- 9. Get Leave Types (Latest Definition)
CREATE OR ALTER PROCEDURE sp_Leave_GetLeaveTypes
AS
BEGIN
    SELECT
        M.LeaveTypeId,
        M.LeaveType,
        CASE
            WHEN EXISTS
            (
                SELECT 1
                FROM DepartmentLeaves DL
                WHERE DL.LeaveTypeId = M.LeaveTypeId
                  AND DL.Status = 'Inactive'
            )
            THEN 'Inactive'
            ELSE 'Active'
        END AS Status
    FROM MasterLeaveTypes M
    ORDER BY M.LeaveTypeId DESC;
END
GO


-- 10. Add Leave Type (Latest Definition)
CREATE OR ALTER PROCEDURE sp_AddLeaveType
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


-- 11. Delete Leave Type (Latest Definition)
CREATE OR ALTER PROCEDURE sp_Leave_DeleteLeaveType
    @LeaveTypeId INT
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM DepartmentLeaves
        WHERE LeaveTypeId = @LeaveTypeId
    )
    OR EXISTS
    (
        SELECT 1
        FROM LeaveRequests
        WHERE LeaveTypeId = @LeaveTypeId
    )
    OR EXISTS
    (
        SELECT 1
        FROM LeaveBalances
        WHERE LeaveTypeId = @LeaveTypeId
    )
    BEGIN
        SELECT 'Leave Type Is Already In Use' AS Message;
        RETURN;
    END

    DELETE FROM MasterLeaveTypes
    WHERE LeaveTypeId = @LeaveTypeId;

    IF @@ROWCOUNT = 0
    BEGIN
        SELECT 'Leave Type Not Found' AS Message;
        RETURN;
    END

    SELECT 'Leave Type Deleted Successfully' AS Message;
END
GO


USE Pulse360_FinalDb;
GO

/* 1. LeaveRequests table mein ApprovedBy column ko NULL allow karein */
DECLARE @ColType NVARCHAR(100);

SELECT @ColType =
    DATA_TYPE +
    CASE
        WHEN DATA_TYPE IN ('varchar', 'nvarchar', 'char', 'nchar')
            THEN '(' + CASE WHEN CHARACTER_MAXIMUM_LENGTH = -1 THEN 'MAX' ELSE CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR(10)) END + ')'
        ELSE ''
    END
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'LeaveRequests'
  AND COLUMN_NAME = 'ApprovedBy';

IF @ColType IS NOT NULL
BEGIN
    EXEC('ALTER TABLE dbo.LeaveRequests ALTER COLUMN ApprovedBy ' + @ColType + ' NULL;');
END
GO

/* 2. Summary Cards fix (taaki Paid Leave aur Sick Leave dono cards wapas dikhein) */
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
    WHERE LB.UserId = @UserId
    GROUP BY
        M.LeaveTypeId,
        M.LeaveType
    ORDER BY M.LeaveTypeId;
END
GO

USE Pulse360_FinalDb;
GO

CREATE OR ALTER PROCEDURE sp_Leave_GetDepartmentLeaveDetails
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