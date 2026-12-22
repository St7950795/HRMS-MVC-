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

    SELECT 'Department Leave Allocated Successfully' AS Message;
END
GO


