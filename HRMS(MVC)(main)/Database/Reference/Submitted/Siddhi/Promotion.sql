USE Pulse360_FinalDb;
SELECT * FROM [User];

ALTER PROCEDURE GetEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS FullName
    FROM [User]
END
EXEC GetEmployees;


CREATE PROC GetDesignations
AS

BEGIN
    SELECT DesignationId, Name
    FROM Designations
END

EXEC GetDesignations;

CREATE PROC GetPromotions
AS
BEGIN
    SELECT * FROM Promotion
END

EXEC GetPromotions;

ALTER PROCEDURE GetPromotions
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
    INNER JOIN [User]
        ON Promotion.UserID = [User].UserId
END
EXEC GetPromotions;

CREATE PROCEDURE InsertPromotion
    @UserID INT,
    @DesignationFrom NVARCHAR(100),
    @DesignationTo NVARCHAR(100),
    @Date DATETIME2
AS
BEGIN
    INSERT INTO Promotion (UserID, DesignationFrom, DesignationTo, Date)
    VALUES (@UserID, @DesignationFrom, @DesignationTo, @Date)
END


CREATE PROCEDURE UpdatePromotion
    @PromotionId INT,
    @UserID INT,
    @DesignationFrom NVARCHAR(100),
    @DesignationTo NVARCHAR(100),
    @Date DATETIME2
AS
BEGIN
    UPDATE Promotion
    SET
        UserID = @UserID,
        DesignationFrom = @DesignationFrom,
        DesignationTo = @DesignationTo,
        Date = @Date
    WHERE PromotionId = @PromotionId
END

CREATE PROCEDURE DeletePromotion
    @PromotionId INT
AS
BEGIN
    DELETE FROM Promotion
    WHERE PromotionId = @PromotionId
END

CREATE PROC GetTodaysPromotions
AS
BEGIN
    SELECT
        p.UserID,
        u.FirstName + ' ' + u.LastName AS EmployeeName,
        u.Email,
        p.DesignationTo,
        p.Date
    FROM Promotion p
    INNER JOIN [User] u ON p.UserID = u.UserId
    WHERE CAST(p.Date AS DATE) = CAST(GETDATE() AS DATE);
END;

SELECT *
FROM Promotion
ORDER BY PromotionId DESC;


SELECT TOP 10 *
FROM [User]


SELECT
    UserId,
    FirstName,
    ProfilePicture
FROM [User];


SELECT * FROM [User];
SELECT DesignationId, Name
FROM Designations;
SELECT
    PromotionId,
    UserID,
    DesignationFrom,
    DesignationTo,
    Date
FROM Promotion;