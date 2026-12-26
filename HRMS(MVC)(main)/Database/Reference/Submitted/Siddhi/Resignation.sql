USE Pulse360_FinalDb;

CREATE OR ALTER PROC GetResignationEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS FullName, DepartmentId
    FROM [User]
END


CREATE OR ALTER PROC GetResignations
AS
BEGIN
    SELECT r.ResignationId,r.UserID,r.DepartmentId,u.FirstName + ' ' + u.LastName AS EmployeeName,u.ProfilePicture,d.Name AS DepartmentName,
    r.Reason,r.NoticeDate,r.ResignDate
    FROM Resignation r
    INNER JOIN [User] u ON r.UserID = u.UserId
    INNER JOIN Departments d ON r.DepartmentId = d.DepartmentId
END

CREATE OR ALTER PROC InsertResignation
    @UserID INT,
    @DepartmentId INT,
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(500)
AS
BEGIN
    INSERT INTO Resignation(UserID,DepartmentId,NoticeDate,ResignDate,Reason)
    VALUES(@UserID,@DepartmentId,@NoticeDate,@ResignDate,@Reason)
END


CREATE OR ALTER PROC GetResignationById
@ResignationId INT
AS
BEGIN
    SELECT *
    FROM Resignation
    WHERE ResignationId = @ResignationId
END

CREATE OR ALTER PROC UpdateResignation
    @ResignationId INT,
    @UserID INT,
    @DepartmentId INT,
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(500)
AS
BEGIN
    UPDATE Resignation
    SET UserID = @UserID,DepartmentId = @DepartmentId,NoticeDate = @NoticeDate,ResignDate = @ResignDate,Reason = @Reason
    WHERE ResignationId = @ResignationId
END


CREATE OR ALTER PROC DeleteResignation
@ResignationId INT
AS
BEGIN
    DELETE FROM Resignation
    WHERE ResignationId = @ResignationId
END