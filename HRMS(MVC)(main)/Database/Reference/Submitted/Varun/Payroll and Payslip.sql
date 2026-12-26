/* =========================================================
   PAYROLL & PAYSLIP - SINGLE FINAL STORED PROCEDURES SCRIPT
   ========================================================= */

-- 1. Employee Dropdown (Role = Employee)
CREATE OR ALTER PROCEDURE sp_Payroll_GetEmployees
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        U.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        U.Email,
        U.PhoneNumber,
        U.DepartmentId,
        D.Name AS DepartmentName,
        U.DesignationtId AS DesignationId,
        DS.Name AS DesignationName
    FROM [User] U
    INNER JOIN Role R ON U.RoleId = R.RoleId
    LEFT JOIN Departments D ON U.DepartmentId = D.DepartmentId
    LEFT JOIN Designations DS ON U.DesignationtId = DS.DesignationId
    WHERE R.RoleName = 'Employee'
    ORDER BY U.FirstName;
END
GO

-- 2. Calculate Salary Preview (Result 1: Earnings, Result 2: Deductions, Result 3: Summary)
CREATE OR ALTER PROCEDURE sp_Payroll_CalculateEmployeeSalary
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

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserId = @UserId)
    BEGIN
        SELECT 'Employee Not Found' AS Message;
        RETURN;
    END

    DECLARE @TotalEarnings DECIMAL(18,2);
    DECLARE @TotalDeductions DECIMAL(18,2);

    SELECT
        E.EarningsId AS EarningId,
        ET.EarningName,
        E.EarningsPercentage,
        CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2)) AS EarningAmount
    FROM [User] U
    INNER JOIN Earning E
        ON U.DepartmentId = E.DepartmentId
       AND U.DesignationtId = E.DesignationId
    INNER JOIN EarningType ET ON E.EarntypeId = ET.EarntypeId
    WHERE U.UserId = @UserId;

    SELECT
        D.DeductionId,
        DT.DeductionsName,
        D.DeductionPercentage,
        CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2)) AS DeductionAmount
    FROM [User] U
    INNER JOIN Deduction D
        ON U.DepartmentId = D.DepartmentId
       AND U.DesignationtId = D.DesignationId
    INNER JOIN DeductionType DT ON D.DeductionTypeId = DT.DeductionTypeId
    WHERE U.UserId = @UserId;

    SELECT @TotalEarnings =
        ISNULL(SUM(CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2))), 0)
    FROM [User] U
    INNER JOIN Earning E
        ON U.DepartmentId = E.DepartmentId
       AND U.DesignationtId = E.DesignationId
    WHERE U.UserId = @UserId;

    SELECT @TotalDeductions =
        ISNULL(SUM(CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2))), 0)
    FROM [User] U
    INNER JOIN Deduction D
        ON U.DepartmentId = D.DepartmentId
       AND U.DesignationtId = D.DesignationId
    WHERE U.UserId = @UserId;

    SELECT
        @TotalSalary AS TotalSalary,
        @TotalEarnings AS TotalEarnings,
        @TotalDeductions AS TotalDeductions,
        @TotalSalary + @TotalEarnings - @TotalDeductions AS NetSalary;
END
GO

-- 3. Add Employee Salary + Earnings + Deductions
CREATE OR ALTER PROCEDURE sp_Payroll_AddEmployeeSalary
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

    SELECT @TotalEarnings =
        ISNULL(SUM(CAST(@TotalSalary * E.EarningsPercentage / 100.0 AS DECIMAL(18,2))), 0)
    FROM [User] U
    INNER JOIN Earning E
        ON U.DepartmentId = E.DepartmentId
       AND U.DesignationtId = E.DesignationId
    WHERE U.UserId = @UserId;

    SELECT @TotalDeductions =
        ISNULL(SUM(CAST(@TotalSalary * D.DeductionPercentage / 100.0 AS DECIMAL(18,2))), 0)
    FROM [User] U
    INNER JOIN Deduction D
        ON U.DepartmentId = D.DepartmentId
       AND U.DesignationtId = D.DesignationId
    WHERE U.UserId = @UserId;

    SET @NetSalary = @TotalSalary + @TotalEarnings - @TotalDeductions;

    BEGIN TRY
        BEGIN TRANSACTION;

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

-- 4. Get One Employee Salary
CREATE OR ALTER PROCEDURE sp_Payroll_GetEmployeeSalary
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

-- 5. Employee Salary List
CREATE OR ALTER PROCEDURE sp_Payroll_GetEmployeeSalaryList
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

-- 6. Delete Employee Salary
CREATE OR ALTER PROCEDURE sp_Payroll_DeleteEmployeeSalary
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

-- 7. Get Earning Types
CREATE OR ALTER PROCEDURE sp_Payroll_GetEarningTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT EarntypeId, EarningName
    FROM EarningType
    ORDER BY EarntypeId DESC;
END
GO

-- 8. Add Earning Type
CREATE OR ALTER PROCEDURE sp_AddEarningType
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

-- 9. Update Earning Type
CREATE OR ALTER PROCEDURE sp_UpdateEarningType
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

-- 10. Delete Earning Type
CREATE OR ALTER PROCEDURE sp_DeleteEarningType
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

-- 11. Get Deduction Types
CREATE OR ALTER PROCEDURE sp_Payroll_GetDeductionTypes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DeductionTypeId, DeductionsName
    FROM DeductionType
    ORDER BY DeductionTypeId DESC;
END
GO

-- 12. Add Deduction Type
CREATE OR ALTER PROCEDURE sp_AddDeductionType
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

-- 13. Update Deduction Type (Fixed @DeductionsName variable)
CREATE OR ALTER PROCEDURE sp_Payroll_UpdateDeductionType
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

-- 14. Delete Deduction Type
CREATE OR ALTER PROCEDURE sp_DeleteDeductionType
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

-- 15. Get Earning Rules
CREATE OR ALTER PROCEDURE sp_GetEarnings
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

-- 16. Add Earning Rule
CREATE OR ALTER PROCEDURE sp_AddEarning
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

    IF NOT EXISTS (SELECT 1 FROM EarningType WHERE EarntypeId = @EarntypeId)
    BEGIN
        SELECT 'Earning Type Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Departments WHERE DepartmentId = @DepartmentId)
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

-- 17. Update Earning Rule
CREATE OR ALTER PROCEDURE sp_Payroll_UpdateEarning
    @EarningsId INT,
    @EarntypeId INT,
    @EarningsPercentage DECIMAL(18,2),
    @DepartmentId INT,
    @DesignationId INT,
    @ModifiedBy NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Earning WHERE EarningsId = @EarningsId)
    BEGIN
        SELECT 'Earning Rule Not Found' AS Message;
        RETURN;
    END

    IF @EarningsPercentage < 0 OR @EarningsPercentage > 100
    BEGIN
        SELECT 'Percentage Must Be Between 0 And 100' AS Message;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM EarningType WHERE EarntypeId = @EarntypeId)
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

-- 18. Delete Earning Rule
CREATE OR ALTER PROCEDURE sp_Payroll_DeleteEarning
    @EarningsId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Earning WHERE EarningsId = @EarningsId)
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

    DELETE FROM Earning WHERE EarningsId = @EarningsId;

    SELECT 'Earning Deleted Successfully' AS Message;
END
GO

-- 19. Get Deduction Rules
CREATE OR ALTER PROCEDURE sp_GetDeductions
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

-- 20. Add Deduction Rule
CREATE OR ALTER PROCEDURE sp_Payroll_AddDeduction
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

    IF NOT EXISTS (SELECT 1 FROM DeductionType WHERE DeductionTypeId = @DeductionTypeId)
    BEGIN
        SELECT 'Deduction Type Not Found' AS Message;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Departments WHERE DepartmentId = @DepartmentId)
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

-- 21. Update Deduction Rule
CREATE OR ALTER PROCEDURE sp_Payroll_UpdateDeduction
    @DeductionId INT,
    @DeductionTypeId INT,
    @DeductionPercentage DECIMAL(18,2),
    @DepartmentId INT,
    @DesignationId INT,
    @ModifiedBy NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Deduction WHERE DeductionId = @DeductionId)
    BEGIN
        SELECT 'Deduction Rule Not Found' AS Message;
        RETURN;
    END

    IF @DeductionPercentage < 0 OR @DeductionPercentage > 100
    BEGIN
        SELECT 'Percentage Must Be Between 0 And 100' AS Message;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM DeductionType WHERE DeductionTypeId = @DeductionTypeId)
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

-- 22. Delete Deduction Rule
CREATE OR ALTER PROCEDURE sp_Payroll_DeleteDeduction
    @DeductionId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Deduction WHERE DeductionId = @DeductionId)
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

    DELETE FROM Deduction WHERE DeductionId = @DeductionId;

    SELECT 'Deduction Deleted Successfully' AS Message;
END
GO

-- 23. Get Employee Earnings
CREATE OR ALTER PROCEDURE sp_Payroll_GetEmployeeEarnings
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

-- 24. Get Employee Deductions
CREATE OR ALTER PROCEDURE sp_Payroll_GetEmployeeDeductions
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

-- 25. Generate / Save Payslip Record
CREATE OR ALTER PROCEDURE sp_Payroll_GeneratePayslip
    @UserId INT,
    @Month NVARCHAR(30),
    @Year INT,
    @PayslipPath NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserId = @UserId)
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

-- 26. Payroll Transaction History
CREATE OR ALTER PROCEDURE sp_Payroll_GetTransactionHistory
    @Month NVARCHAR(30) = NULL,
    @Year INT = NULL,
    @DepartmentId INT = NULL,
    @DesignationId INT = NULL,
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.PayslipId,
        U.UserId,
        U.FirstName + ' ' + U.LastName AS EmployeeName,
        DS.Name AS DesignationName,
        U.Email,
        U.PhoneNumber,
        DP.Name AS DepartmentName,
        P.GeneratedOn,
        P.[Month],
        P.[Year],
        P.PayslipPath
    FROM Payslips P
    INNER JOIN [User] U ON P.UserId = U.UserId
    LEFT JOIN Departments DP ON U.DepartmentId = DP.DepartmentId
    LEFT JOIN Designations DS ON U.DesignationtId = DS.DesignationId
    WHERE
        (@Month IS NULL OR @Month = '' OR P.[Month] = @Month)
        AND (@Year IS NULL OR @Year = 0 OR P.[Year] = @Year)
        AND (@DepartmentId IS NULL OR @DepartmentId = 0 OR U.DepartmentId = @DepartmentId)
        AND (@DesignationId IS NULL OR @DesignationId = 0 OR U.DesignationtId = @DesignationId)
        AND
        (
            @Search IS NULL
            OR @Search = ''
            OR U.FirstName LIKE '%' + @Search + '%'
            OR U.LastName LIKE '%' + @Search + '%'
            OR U.Email LIKE '%' + @Search + '%'
        )
    ORDER BY P.GeneratedOn DESC;
END
GO

-- 27. Get Payslip By Id
CREATE OR ALTER PROCEDURE sp_Payroll_GetPayslipById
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

-- 28. Delete Payslip Record
CREATE OR ALTER PROCEDURE sp_Payroll_DeletePayslip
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

USE Pulse360_FinalDb;
GO

CREATE OR ALTER PROCEDURE sp_Payroll_GetEmployees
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