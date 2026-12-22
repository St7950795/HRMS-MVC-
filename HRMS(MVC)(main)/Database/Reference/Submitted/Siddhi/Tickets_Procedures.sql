USE Pulse360_FinalDb;

CREATE OR ALTER PROC InsertTicket
    @Subject NVARCHAR(200),
    @Description NVARCHAR(MAX),
    @Priority NVARCHAR(20),
    @RaisedBy INT
AS
BEGIN
    INSERT INTO Tickets (TicketTitle, EventCategory, Subject, TicketDescription, Priority, Status, Visibility, CreatedAt, RaisedBy)
    VALUES (@Subject, 'General', @Subject, @Description, @Priority, 'Open', 'Public', SYSDATETIME(), @RaisedBy)

    DECLARE @NewId INT = SCOPE_IDENTITY()

    UPDATE Tickets
    SET TicketNo = 'TKT-' + CAST(10000 + @NewId AS NVARCHAR(10))
    WHERE TicketId = @NewId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@NewId, NULL, 'Open', @RaisedBy, 'Ticket raised')

    SELECT @NewId AS TicketId
END

CREATE OR ALTER PROC GetNextTicketNo
AS
BEGIN
    SELECT 'TKT-' + CAST(10000 + CAST(IDENT_CURRENT('Tickets') AS INT) + 1 AS NVARCHAR(10)) AS NextNo
END

CREATE OR ALTER PROC GetTickets
    @Mode NVARCHAR(20),
    @UserId INT
AS
BEGIN
    SELECT t.TicketId, t.TicketNo, t.TicketTitle,
           CAST(t.EventCategory AS NVARCHAR(100)) AS EventCategory,
           t.Subject, t.TicketDescription, t.Priority, t.Status, t.CreatedAt,
           r.FirstName + ' ' + r.LastName AS RaisedByName,
           a.FirstName + ' ' + a.LastName AS AssignedToName,
           m.FirstName + ' ' + m.LastName AS AssignedByName,
           (SELECT COUNT(*) FROM TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM Tickets t
    LEFT JOIN [User] r ON t.RaisedBy = r.UserId
    LEFT JOIN [User] a ON t.AssignedTo = a.UserId
    LEFT JOIN [User] m ON t.AssignedBy = m.UserId
    WHERE (@Mode = 'All')
       OR (@Mode = 'Raised' AND t.RaisedBy = @UserId)
       OR (@Mode = 'Assigned' AND t.AssignedTo = @UserId)
       OR (@Mode = 'Pending' AND t.Status = 'Open')
    ORDER BY t.CreatedAt DESC
END

CREATE OR ALTER PROC GetTicketById
    @TicketId INT
AS
BEGIN
    SELECT t.TicketId, t.TicketNo, t.TicketTitle,
           CAST(t.EventCategory AS NVARCHAR(100)) AS EventCategory,
           t.Subject, t.TicketDescription, t.Priority, t.Status, t.Visibility,
           t.RaisedBy, t.AssignedTo, t.AssignedBy,
           t.CreatedAt, t.AssignedDate, t.StartedDate, t.ResolvedDate, t.ClosedDate,
           r.FirstName + ' ' + r.LastName AS RaisedByName,
           a.FirstName + ' ' + a.LastName AS AssignedToName,
           m.FirstName + ' ' + m.LastName AS AssignedByName,
           (SELECT COUNT(*) FROM TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM Tickets t
    LEFT JOIN [User] r ON t.RaisedBy = r.UserId
    LEFT JOIN [User] a ON t.AssignedTo = a.UserId
    LEFT JOIN [User] m ON t.AssignedBy = m.UserId
    WHERE t.TicketId = @TicketId
END

CREATE OR ALTER PROC GetTicketEmployees
AS
BEGIN
    SELECT UserId, FirstName + ' ' + LastName AS EmployeeName
    FROM [User]
    ORDER BY FirstName
END

CREATE OR ALTER PROC AssignTicket
    @TicketId INT,
    @AssignedTo INT,
    @AssignedBy INT,
    @Comment NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET AssignedTo = @AssignedTo, AssignedBy = @AssignedBy,
        AssignedDate = SYSDATETIME(), Status = 'Assigned'
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Assigned', @AssignedBy, @Comment)

    IF @Comment <> ''
        INSERT INTO TicketReplies (TicketId, ReplyMessage, RepliedBy, RepliedAt)
        SELECT @TicketId, @Comment, FirstName + ' ' + LastName, SYSDATETIME()
        FROM [User] WHERE UserId = @AssignedBy
END

CREATE OR ALTER PROC AssignTicketByAdmin
    @TicketId INT,
    @AssignedTo INT,
    @Comment NVARCHAR(MAX)
AS
BEGIN
    DECLARE @AdminId INT
    SELECT TOP 1 @AdminId = UserId FROM [User] WHERE FirstName = 'admin'

    IF @AdminId IS NULL
        SET @AdminId = @AssignedTo

    EXEC AssignTicket @TicketId, @AssignedTo, @AdminId, @Comment
END

CREATE OR ALTER PROC StartTicketWork
    @TicketId INT,
    @UserId INT
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET Status = 'In Progress', StartedDate = SYSDATETIME()
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'In Progress', @UserId, 'Work started')
END

CREATE OR ALTER PROC ResolveTicket
    @TicketId INT,
    @ResolvedBy INT,
    @Solution NVARCHAR(MAX),
    @Notes NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    INSERT INTO TicketResolution (TicketId, ResolvedBy, Solution, ResolutionNotes, ResolvedDate)
    VALUES (@TicketId, @ResolvedBy, @Solution, @Notes, SYSDATETIME())

    UPDATE Tickets
    SET Status = 'Resolved', ResolvedDate = SYSDATETIME()
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Resolved', @ResolvedBy, 'Solution submitted')
END



CREATE OR ALTER PROC CloseTicket
    @TicketId INT,
    @UserId INT
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET Status = 'Closed', ClosedDate = SYSDATETIME()
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Closed', @UserId, 'Solution accepted')
END



CREATE OR ALTER PROC ReopenTicket
    @TicketId INT,
    @UserId INT,
    @Remarks NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OldStatus NVARCHAR(30)
    SELECT @OldStatus = Status FROM Tickets WHERE TicketId = @TicketId

    UPDATE Tickets
    SET Status = 'Reopened', ResolvedDate = NULL
    WHERE TicketId = @TicketId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@TicketId, @OldStatus, 'Reopened', @UserId, @Remarks)
END


CREATE OR ALTER PROC AddTicketReply
    @TicketId INT,
    @UserId INT,
    @Message NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO TicketReplies (TicketId, ReplyMessage, RepliedBy, RepliedAt)
    SELECT @TicketId, @Message, FirstName + ' ' + LastName, SYSDATETIME()
    FROM [User] WHERE UserId = @UserId
END


CREATE OR ALTER PROC AddAdminTicketReply
    @TicketId INT,
    @Message NVARCHAR(MAX)
AS
BEGIN
    INSERT INTO TicketReplies (TicketId, ReplyMessage, RepliedBy, RepliedAt)
    VALUES (@TicketId, @Message, 'admin', SYSDATETIME())
END


CREATE OR ALTER PROC GetTicketReplies
    @TicketId INT
AS
BEGIN
    SELECT ReplyId, ReplyMessage, RepliedBy, RepliedAt
    FROM TicketReplies
    WHERE TicketId = @TicketId
    ORDER BY RepliedAt
END

CREATE OR ALTER PROC GetTicketResolution
    @TicketId INT
AS
BEGIN
    SELECT TOP 1 x.Solution, x.ResolutionNotes, x.ResolvedDate,
           u.FirstName + ' ' + u.LastName AS ResolvedByName
    FROM TicketResolution x
    INNER JOIN [User] u ON x.ResolvedBy = u.UserId
    WHERE x.TicketId = @TicketId
    ORDER BY x.ResolvedDate DESC
END


CREATE OR ALTER PROC GetTicketHistory
    @TicketId INT
AS
BEGIN
    SELECT h.OldStatus, h.NewStatus, h.ChangedDate, h.Remarks,
           u.FirstName + ' ' + u.LastName AS ChangedByName
    FROM TicketHistory h
    LEFT JOIN [User] u ON h.ChangedBy = u.UserId
    WHERE h.TicketId = @TicketId
    ORDER BY h.ChangedDate, h.HistoryId
END


CREATE OR ALTER PROC InsertTicketAttachment
    @TicketId INT,
    @FileName NVARCHAR(255),
    @FilePath NVARCHAR(500),
    @UploadedBy INT
AS
BEGIN
    INSERT INTO TicketAttachment (TicketId, FileName, FilePath, UploadedBy, UploadedDate)
    VALUES (@TicketId, @FileName, @FilePath, @UploadedBy, SYSDATETIME())
END


CREATE OR ALTER PROC GetTicketAttachments
    @TicketId INT
AS
BEGIN
    SELECT AttachmentId, FileName, FilePath, UploadedDate
    FROM TicketAttachment
    WHERE TicketId = @TicketId
END


CREATE OR ALTER PROC GetTicketCategories
AS
BEGIN
    SELECT c.CategoryId, c.CategoryName,
           (SELECT COUNT(*) FROM Tickets t
            WHERE CAST(t.EventCategory AS NVARCHAR(100)) = c.CategoryName) AS TicketCount
    FROM TicketCategory c
    ORDER BY c.CategoryName
END


CREATE OR ALTER PROC InsertTicketCategory
    @CategoryName NVARCHAR(100)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM TicketCategory WHERE CategoryName = @CategoryName)
        SELECT 0 AS Result
    ELSE
    BEGIN
        INSERT INTO TicketCategory (CategoryName) VALUES (@CategoryName)
        SELECT 1 AS Result
    END
END


CREATE OR ALTER PROC InsertTicketByAdmin
    @TicketTitle NVARCHAR(200),
    @EventCategory NVARCHAR(100),
    @Subject NVARCHAR(200),
    @AssignedTo INT,
    @Priority NVARCHAR(20),
    @Status NVARCHAR(30),
    @Description NVARCHAR(MAX),
    @Visibility NVARCHAR(10) = 'Public'
AS
BEGIN
    DECLARE @AdminId INT
    SELECT TOP 1 @AdminId = UserId FROM [User] WHERE FirstName = 'admin'

    IF @AdminId IS NULL
        SET @AdminId = @AssignedTo

    INSERT INTO Tickets (TicketTitle, EventCategory, Subject, AssignedBy, AssignedTo,
                         TicketDescription, Priority, Status, Visibility, CreatedAt, RaisedBy, AssignedDate)
    VALUES (@TicketTitle, @EventCategory, @Subject, @AdminId, NULLIF(@AssignedTo, 0),
            @Description, @Priority, @Status, @Visibility, SYSDATETIME(), @AdminId,
            CASE WHEN @AssignedTo > 0 THEN SYSDATETIME() ELSE NULL END)

    DECLARE @NewId INT = SCOPE_IDENTITY()

    UPDATE Tickets
    SET TicketNo = 'TKT-' + CAST(10000 + @NewId AS NVARCHAR(10))
    WHERE TicketId = @NewId

    INSERT INTO TicketHistory (TicketId, OldStatus, NewStatus, ChangedBy, Remarks)
    VALUES (@NewId, NULL, @Status, @AdminId, 'Ticket created by admin')

    SELECT @NewId AS TicketId
END


CREATE OR ALTER PROC AssignTicketByManager
    @TicketId INT,
    @AssignedTo INT,
    @Comment NVARCHAR(MAX)
AS
BEGIN
    DECLARE @ManagerId INT
    SELECT TOP 1 @ManagerId = UserId FROM [User]
    WHERE FirstName = 'Krish' AND LastName = 'Kheloji'

    EXEC AssignTicket @TicketId, @AssignedTo, @ManagerId, @Comment
END



CREATE OR ALTER PROC GetAssignableEmployees
    @TicketId INT
AS
BEGIN
    DECLARE @ManagerId INT
    DECLARE @SenderId INT

    SELECT TOP 1 @ManagerId = UserId FROM [User]
    WHERE FirstName = 'Krish' AND LastName = 'Kheloji'

    SELECT @SenderId = RaisedBy FROM Tickets WHERE TicketId = @TicketId

    SELECT UserId, FirstName + ' ' + LastName AS EmployeeName
    FROM [User]
    WHERE UserId <> ISNULL(@ManagerId, 0)
      AND UserId <> ISNULL(@SenderId, 0)
    ORDER BY FirstName
END

CREATE OR ALTER PROC GetMyTickets
    @Mode NVARCHAR(20),
    @UserId INT
AS
BEGIN
    SELECT t.TicketId, t.TicketNo, t.TicketTitle,
           CAST(t.EventCategory AS NVARCHAR(100)) AS EventCategory,
           t.Subject, t.TicketDescription, t.Priority, t.Status, t.CreatedAt,
           r.FirstName + ' ' + r.LastName AS RaisedByName,
           a.FirstName + ' ' + a.LastName AS AssignedToName,
           m.FirstName + ' ' + m.LastName AS AssignedByName,
           (SELECT COUNT(*) FROM TicketReplies x WHERE x.TicketId = t.TicketId) AS CommentCount
    FROM Tickets t
    LEFT JOIN [User] r ON t.RaisedBy = r.UserId
    LEFT JOIN [User] a ON t.AssignedTo = a.UserId
    LEFT JOIN [User] m ON t.AssignedBy = m.UserId
    WHERE (@Mode = 'Raised' AND t.RaisedBy = @UserId)
       OR (@Mode = 'Assigned' AND t.AssignedTo = @UserId)
    ORDER BY t.TicketId DESC
END

