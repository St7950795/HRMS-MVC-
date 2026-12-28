CREATE OR ALTER PROC GetPromotions
AS
BEGIN
    SELECT
        Promotion.PromotionId,
        [User].FirstName + ' ' + [User].LastName AS EmployeeName,
        [User].ProfilePicture AS ProfilePicture,
        Promotion.DesignationFrom,
        Promotion.DesignationTo,
        Promotion.Date
    FROM Promotion
    INNER JOIN [User] ON Promotion.UserID = [User].UserId
END
GO

CREATE OR ALTER PROC GetPromotionById
@PromotionId INT
AS
BEGIN
    SELECT * FROM Promotion
    WHERE PromotionId = @PromotionId
END
GO

CREATE OR ALTER PROC InsertPromotion
@UserID INT,
@DesignationFrom NVARCHAR(100),
@DesignationTo NVARCHAR(100),
@Date DATETIME2
AS
BEGIN
    INSERT INTO Promotion(UserID, DesignationFrom, DesignationTo, Date)
    VALUES(@UserID, @DesignationFrom, @DesignationTo, @Date)
END
GO

CREATE OR ALTER PROC UpdatePromotion
@PromotionId INT,
@UserID INT,
@DesignationFrom NVARCHAR(100),
@DesignationTo NVARCHAR(100),
@Date DATETIME2
AS
BEGIN
    UPDATE Promotion SET UserID = @UserID,DesignationFrom = @DesignationFrom,DesignationTo = @DesignationTo,Date = @Date
    WHERE PromotionId = @PromotionId
END
GO

CREATE OR ALTER PROC DeletePromotion
@PromotionId INT
AS
BEGIN
    DELETE FROM Promotion
    WHERE PromotionId = @PromotionId
END
GO

CREATE OR ALTER PROC GetEmployees
AS
BEGIN
    SELECT UserId,FirstName + ' ' + LastName AS FullName
    FROM [User]
END
GO

CREATE OR ALTER PROC GetDesignations
AS
BEGIN
    SELECT DesignationId,Name
    FROM Designations
END
GO

CREATE OR ALTER PROC GetTodaysPromotions
    @UserID INT
AS
BEGIN
    SELECT TOP 1
        p.UserID,
        u.FirstName + ' ' + u.LastName AS EmployeeName,
        u.Email,
        p.DesignationTo,
        p.Date
    FROM Promotion p
    INNER JOIN [User] u ON p.UserID = u.UserId
    WHERE p.UserID = @UserID
      AND CAST(p.Date AS DATE) = CAST(GETDATE() AS DATE)
    ORDER BY p.PromotionId DESC;
END
GO

CREATE OR ALTER PROC UpdateEmployeeDesignation
@UserID INT,
@DesignationTo NVARCHAR(100)
AS
BEGIN
    UPDATE [User] SET DesignationtId =(
        SELECT DesignationId
        FROM Designations
        WHERE Name = @DesignationTo
    )
    WHERE UserId = @UserID;
END
GO
