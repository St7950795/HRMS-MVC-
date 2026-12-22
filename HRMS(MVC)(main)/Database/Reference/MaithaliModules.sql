-- Install in the working Pulse360 database after restoring its schema.
-- The module tables are separate from existing event, training, and document data.
IF OBJECT_ID(N'dbo.[User]', N'U') IS NULL OR OBJECT_ID(N'dbo.[Role]', N'U') IS NULL
    THROW 50000, 'Restore the Pulse360 user and role tables before installing the modules.', 1;
GO

IF OBJECT_ID(N'dbo.HrmsFm_Eventtype', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_Eventtype
(
    Eventypeid int IDENTITY PRIMARY KEY, Eventtypename varchar(100) NOT NULL, Eventcolor varchar(100) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.HrmsFm_Events', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_Events
(
    Eventid int IDENTITY PRIMARY KEY, Eventtitle varchar(100) NOT NULL, [date] date NOT NULL,
    Eventypeid int NOT NULL REFERENCES dbo.HrmsFm_Eventtype(Eventypeid), [status] varchar(100) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.HrmsFm_Trainer', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_Trainer
(
    TrainerId int IDENTITY PRIMARY KEY, FirstName varchar(100) NOT NULL, LastName varchar(100) NOT NULL,
    Email varchar(100) NOT NULL, Description varchar(100) NOT NULL, [Status] varchar(100) NOT NULL,
    Phone varchar(100) NOT NULL, [Profile] varchar(100) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.HrmsFm_TrainingType', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_TrainingType
(
    Trainingtypeid int IDENTITY PRIMARY KEY, TrainingType varchar(100) NOT NULL,
    Description varchar(100) NOT NULL, [status] varchar(100) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.HrmsFm_Training', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_Training
(
    Trainingid int IDENTITY PRIMARY KEY, TrainerId int NOT NULL REFERENCES dbo.HrmsFm_Trainer(TrainerId),
    Trainingtypeid int NOT NULL REFERENCES dbo.HrmsFm_TrainingType(Trainingtypeid),
    Roleid int NOT NULL REFERENCES dbo.[Role](RoleId), Trainingcost decimal(9,2) NOT NULL,
    Description varchar(100) NOT NULL, [status] varchar(100) NOT NULL, startdate date NOT NULL, enddate date NOT NULL
);
GO

IF OBJECT_ID(N'dbo.HrmsFm_Admindocuments', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_Admindocuments
(
    DocumentId int IDENTITY PRIMARY KEY, UserId int NOT NULL REFERENCES dbo.[User](UserId),
    DocumentType varchar(100) NOT NULL, FilePath varchar(100) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.HrmsFm_EmployeeDocuments', N'U') IS NULL
CREATE TABLE dbo.HrmsFm_EmployeeDocuments
(
    DocumentId int IDENTITY PRIMARY KEY, UserId int NOT NULL REFERENCES dbo.[User](UserId),
    DocumentName varchar(200) NOT NULL, FilePath varchar(500) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_addevents
    @Eventtitle varchar(100), @date date, @Eventypeid int, @status varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Events(Eventtitle, [date], Eventypeid, [status]) VALUES (@Eventtitle, @date, @Eventypeid, @status);
    SELECT 'Event added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_Eventtype
    @Eventtypename varchar(100), @Eventcolor varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Eventtype(Eventtypename, Eventcolor) VALUES (@Eventtypename, @Eventcolor);
    SELECT 'Event type added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_deleteeventtype
    @Eventypeid int
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.HrmsFm_Events WHERE Eventypeid = @Eventypeid)
        SELECT 'This event type is in use.';
    ELSE
    BEGIN
        DELETE dbo.HrmsFm_Eventtype WHERE Eventypeid = @Eventypeid;
        SELECT 'Event type deleted.';
    END
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_fetchevents
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.Eventid, e.Eventypeid, e.Eventtitle, CONVERT(char(10), e.[date], 23) AS [date], e.[status], t.Eventcolor
    FROM dbo.HrmsFm_Events e
    JOIN dbo.HrmsFm_Eventtype t ON t.Eventypeid = e.Eventypeid ORDER BY e.[date], e.Eventid;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_fetcheventtype
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Eventypeid, Eventtypename, Eventcolor FROM dbo.HrmsFm_Eventtype ORDER BY Eventtypename;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_FetchEventById
    @Eventid int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.Eventid, e.Eventypeid, e.Eventtitle, CONVERT(char(10), e.[date], 23) AS [date], e.[status], t.Eventcolor
    FROM dbo.HrmsFm_Events e
    JOIN dbo.HrmsFm_Eventtype t ON t.Eventypeid = e.Eventypeid WHERE e.Eventid = @Eventid;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_DeleteEvent
    @Eventid int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_Events WHERE Eventid = @Eventid;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_AddTrainer
    @FirstName varchar(100), @LastName varchar(100), @Email varchar(100), @Description varchar(100),
    @Status varchar(100), @Phone varchar(100), @Profile varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Trainer(FirstName, LastName, Email, Description, [Status], Phone, [Profile])
    VALUES (@FirstName, @LastName, @Email, @Description, @Status, @Phone, @Profile);
    SELECT 'Trainer added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_FetchTrainer
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.HrmsFm_Trainer ORDER BY FirstName, LastName;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_GetTrainer
    @TrainerId int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.HrmsFm_Trainer WHERE TrainerId = @TrainerId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_UpdateTrainer
    @TrainerId int, @FirstName varchar(100), @LastName varchar(100), @Email varchar(100), @Description varchar(100),
    @Status varchar(100), @Phone varchar(100), @Profile varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HrmsFm_Trainer SET FirstName = @FirstName, LastName = @LastName, Email = @Email,
        Description = @Description, [Status] = @Status, Phone = @Phone, [Profile] = @Profile
    WHERE TrainerId = @TrainerId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_AddTriningtype
    @TrainingType varchar(100), @Description varchar(100), @status varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_TrainingType(TrainingType, Description, [status]) VALUES (@TrainingType, @Description, @status);
    SELECT 'Training type added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_fetchtrainingtype
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.HrmsFm_TrainingType ORDER BY TrainingType;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_addTraining
    @TrainerId int, @Trainingtypeid int, @Roleid int, @Trainingcost decimal(9,2),
    @Description varchar(100), @status varchar(100), @startdate date, @enddate date
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Training(TrainerId, Trainingtypeid, Roleid, Trainingcost, Description, [status], startdate, enddate)
    VALUES (@TrainerId, @Trainingtypeid, @Roleid, @Trainingcost, @Description, @status, @startdate, @enddate);
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_GetTraining
    @Trainingid int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Trainingid, TrainerId, Trainingtypeid, Roleid, Trainingcost, Description, [status],
           CONVERT(char(10), startdate, 23) AS startdate, CONVERT(char(10), enddate, 23) AS enddate
    FROM dbo.HrmsFm_Training WHERE Trainingid = @Trainingid;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_UpdateTraining
    @Trainingid int, @TrainerId int, @Trainingtypeid int, @Roleid int, @Trainingcost decimal(9,2),
    @Description varchar(100), @status varchar(100), @startdate date, @enddate date
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HrmsFm_Training SET TrainerId = @TrainerId, Trainingtypeid = @Trainingtypeid,
        Roleid = @Roleid, Trainingcost = @Trainingcost, Description = @Description,
        [status] = @status, startdate = @startdate, enddate = @enddate
    WHERE Trainingid = @Trainingid;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_deletetraining
    @Trainingid int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_Training WHERE Trainingid = @Trainingid;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_fetchrole
AS
BEGIN
    SET NOCOUNT ON;
    SELECT RoleId, RoleName FROM dbo.[Role] ORDER BY RoleName;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_fetchtraining
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.Trainingid, tr.FirstName, tt.TrainingType, r.RoleName, t.Trainingcost, t.Description, t.[Status],
           CONVERT(char(10), t.startdate, 23) AS Startdate, CONVERT(char(10), t.enddate, 23) AS Enddate
    FROM dbo.HrmsFm_Training t
    JOIN dbo.HrmsFm_Trainer tr ON tr.TrainerId = t.TrainerId
    JOIN dbo.HrmsFm_TrainingType tt ON tt.Trainingtypeid = t.Trainingtypeid
    JOIN dbo.[Role] r ON r.RoleId = t.Roleid
    ORDER BY t.startdate DESC, t.Trainingid DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_getusers
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, Email FROM dbo.[User] WHERE [Status] = 'Active' ORDER BY Email;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_saveadmindocument
    @UserId int, @DocumentType varchar(100), @FilePath varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_Admindocuments(UserId, DocumentType, FilePath) VALUES (@UserId, @DocumentType, @FilePath);
    SELECT 'Document uploaded.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_fetchadmindocuments
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DocumentId, d.DocumentType, d.UserId, u.Email, d.FilePath
    FROM dbo.HrmsFm_Admindocuments d JOIN dbo.[User] u ON u.UserId = d.UserId
    ORDER BY d.DocumentId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_deleteadmindocument
    @DocumentId int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_Admindocuments OUTPUT deleted.FilePath WHERE DocumentId = @DocumentId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_SaveEmployeeDocument
    @UserId int, @DocumentName varchar(200), @FilePath varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.HrmsFm_EmployeeDocuments(UserId, DocumentName, FilePath) VALUES (@UserId, @DocumentName, @FilePath);
    SELECT 'Document uploaded.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_DeleteEmployeeDocument
    @DocumentId int, @UserId int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE dbo.HrmsFm_EmployeeDocuments OUTPUT deleted.FilePath
    WHERE DocumentId = @DocumentId AND UserId = @UserId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_GetEmployeeDocuments
    @UserId int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DocumentId, UserId, DocumentName, FilePath FROM dbo.HrmsFm_EmployeeDocuments
    WHERE UserId = @UserId ORDER BY DocumentId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_fetchemployeedocuments
    @UserId int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.HrmsFm_sp_GetEmployeeDocuments @UserId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_deletetrainer
    @TrainerId int
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.HrmsFm_Training WHERE TrainerId = @TrainerId)
        SELECT 'Trainer is assigned to training.';
    ELSE
    BEGIN
        DELETE dbo.HrmsFm_Trainer WHERE TrainerId = @TrainerId;
        SELECT 'Trainer deleted.';
    END
END;
GO

CREATE OR ALTER PROCEDURE dbo.HrmsFm_sp_deletetrainingtype
    @Trainingtypeid int
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.HrmsFm_Training WHERE Trainingtypeid = @Trainingtypeid)
        SELECT 'Training type is assigned to training.';
    ELSE
    BEGIN
        DELETE dbo.HrmsFm_TrainingType WHERE Trainingtypeid = @Trainingtypeid;
        SELECT 'Training type deleted.';
    END
END;
GO
