USE Pulse360_FinalDb;

CREATE OR ALTER PROC GetTerminations
AS
BEGIN
    SELECT t.TerminationId,
           t.UserID,
           u.FirstName + ' ' + u.LastName AS EmployeeName,
           u.ProfilePicture,
           t.TerminationType,
           t.NoticeDate,
           t.ResignDate,
           t.Reason
    FROM Termination t
    INNER JOIN [User] u ON t.UserID = u.UserId
    ORDER BY t.TerminationId
END

CREATE OR ALTER PROC GetTerminationById
    @TerminationId INT
AS
BEGIN
    SELECT TerminationId, UserID, TerminationType, NoticeDate, ResignDate, Reason
    FROM Termination
    WHERE TerminationId = @TerminationId
END

CREATE OR ALTER PROC InsertTermination
    @UserID INT,
    @TerminationType NVARCHAR(100),
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO Termination (UserID, TerminationType, NoticeDate, ResignDate, Reason)
    VALUES (@UserID, @TerminationType, @NoticeDate, @ResignDate, @Reason)
END

CREATE OR ALTER PROC UpdateTermination
    @TerminationId INT,
    @UserID INT,
    @TerminationType NVARCHAR(100),
    @NoticeDate DATETIME2,
    @ResignDate DATETIME2,
    @Reason NVARCHAR(MAX)
AS
BEGIN
    UPDATE Termination
    SET UserID = @UserID,
        TerminationType = @TerminationType,
        NoticeDate = @NoticeDate,
        ResignDate = @ResignDate,
        Reason = @Reason
    WHERE TerminationId = @TerminationId
END


CREATE OR ALTER PROC DeleteTermination
    @TerminationId INT
AS
BEGIN
    DELETE FROM Termination
    WHERE TerminationId = @TerminationId
END


