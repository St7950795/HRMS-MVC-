
--Tables

create table Eventtype
(
Eventypeid int primary key identity,
Eventtypename varchar(100),
Eventcolor varchar(100)
);


drop table Events;

create table Events
(
Eventid int primary key identity,
Eventtitle varchar(100),
date varchar(100),
Eventypeid int,
status varchar(100)
foreign key(Eventypeid) references Eventtype(Eventypeid)
);


create table Trainer
(
TrainerId int primary key identity,
FirstName varchar(100),
LastName varchar(100),
Role varchar(100),
Email varchar(100),
Description varchar(100),
Status varchar(100),
Phone varchar(100),
Profile varchar(100)
);


create table TrainingType
(
Trainingtypeid int primary key identity,
TrainingType varchar(100),
Description varchar(100),
status varchar(100)
);



create table Training
(
Trainingid int primary key identity ,
TrainerId int ,
Trainingtypeid int,
Roleid int ,
Trainingcost decimal(9,2),
Description varchar(100),
status varchar(100),
startdate varchar(100),
enddate varchar(100),

foreign key(TrainerId) references Trainer(TrainerId),
foreign key(Trainingtypeid) references TrainingType(Trainingtypeid),
foreign key(Roleid) references Role(Roleid)
);


create table Admindocuments
(
documentid int primary key identity,
userid int,
documenttype varchar(100),
filepath varchar(100),

foreign key(userid) references users(userid)
);



CREATE TABLE EmployeeDocuments
(
    DocumentId int primary key identity,
    UserId INT ,
    DocumentName VARCHAR(200) ,
    FilePath VARCHAR(500) 
);



--procedure
--event module

create procedure sp_addevents
@Eventtitle varchar(100),
@date varchar(100),
@Eventypeid int,
@status varchar(100)
as
begin
insert into Events(Eventtitle,date,Eventypeid,status) values(@Eventtitle,@date,@Eventypeid,@status);
select 'Event  add successfully' as msg;
end;



create procedure sp_deleteeventtype
@Eventypeid int
as
begin
delete from Eventtype where Eventypeid=@Eventypeid;
end;


alter procedure sp_Eventtype
@Eventtypename varchar(100),
@Eventcolor varchar(100)
as
begin
insert into Eventtype(Eventtypename,Eventcolor) values(@Eventtypename,@Eventcolor);
select 'Event type add successfully' as msg;
end;

ALTER PROCEDURE fetchevents
AS
BEGIN
    SELECT
        e.Eventid,
        e.Eventtitle,
        e.date,
        e.Eventypeid,
        e.status,
        t.Eventcolor AS Eventcolor
    FROM Events e
    INNER JOIN Eventtype t
        ON e.Eventypeid = t.Eventypeid;
END;


create procedure fetcheventtype
as
begin
select * from Eventtype;
end;


alter PROCEDURE sp_FetchEventById
    @Eventid INT
AS
BEGIN
    SELECT Eventid, Eventtitle, Status, Date
    FROM Events
    WHERE Eventid = @Eventid;
END


CREATE PROCEDURE sp_DeleteEvent
    @Eventid INT
AS
BEGIN
    DELETE FROM Events
    WHERE Eventid = @Eventid;
END


--training


alter procedure sp_AddTrainer
@FirstName varchar(100),
@LastName varchar(100),
@Email varchar(100),
@Description varchar(100),
@Status varchar(100),
@Phone varchar(100),
@Profile varchar(100)
as
begin
insert into Trainer(FirstName,LastName,Email,Description,Status,Phone,Profile) values(@FirstName,@LastName,@Email,@Description,@Status,@Phone,@Profile);
select 'Trainer added successfully' as msg;
end;

create procedure sp_FetchTrainer
as
begin
select * from Trainer;
end;


ALTER PROCEDURE sp_deletetrainer
    @TrainerId INT
AS
BEGIN
    DECLARE @Total INT;

    SELECT @Total = COUNT(*)
    FROM Training
    WHERE TrainerId = @TrainerId;

    IF @Total > 0
    BEGIN
        SELECT 'Trainer is assigned to training. Cannot delete.' AS Message;
    END
    ELSE
    BEGIN
        DELETE FROM Trainer
        WHERE TrainerId = @TrainerId;

        SELECT 'Trainer deleted successfully.' AS Message;
    END
END


ALTER PROCEDURE sp_deletetrainingtype
    @Trainingtypeid INT
AS
BEGIN
    DECLARE @Total INT;

    SELECT @Total = COUNT(*)
    FROM Training
    WHERE Trainingtypeid = @Trainingtypeid;

    IF @Total > 0
    BEGIN
        SELECT 'Training type is already assigned. Cannot delete.' AS Message;
    END
    ELSE
    BEGIN
        DELETE FROM Trainingtype
        WHERE Trainingtypeid = @Trainingtypeid;

        SELECT 'Training type deleted successfully.' AS Message;
    END
END


create procedure sp_AddTriningtype
@TrainingType varchar(100),
@Description varchar(100),
@status varchar(100)
as
begin
insert into TrainingType(TrainingType,Description,status) values(@TrainingType,@Description,@status);
select 'Training type added Successfully' as msg;
end;

create  procedure fetchtrainingtype
as
begin
select * from TrainingType;
end;



create procedure sp_deletetraining
@Trainingid int
as
begin
delete from  Training where Trainingid=@Trainingid;
end;

create procedure sp_addTraining
@TrainerId int ,
@Trainingtypeid int,
@Roleid int ,
@Trainingcost decimal(9,2),
@Description varchar(100),
@status varchar(100),
@startdate varchar(100),
@enddate varchar(100)
as
begin
insert into Training(TrainerId,Trainingtypeid, Roleid,Trainingcost,Description,status,startdate,enddate) 
values(@TrainerId,@Trainingtypeid ,@Roleid  ,@Trainingcost,
@Description,@status ,@startdate ,@enddate)
end;


create procedure sp_fetchrole
as
begin
select * from Role;
end;


create procedure sp_fetchtraining
as
begin
select t.Trainingid,
    tr.FirstName,
    tt.Trainingtype,
    r.RoleName,
    t.Trainingcost,
    t.Description,
    t.Status,
    t.Startdate,
    t.Enddate from Training t INNER JOIN Trainer tr on t.TrainerId=tr.TrainerId  INNER JOIN TrainingType tt on t.Trainingtypeid=tt.Trainingtypeid INNER JOIN Role r on 
t.Roleid=r.Roleid;
end;



--fileupload

create procedure sp_getusers
as
begin
select userid,email from users;
end;


create procedure sp_saveadmindocument
@userid int,
@documenttype varchar(100),
@filepath varchar(100)
as
begin
insert into Admindocuments(userid,documenttype,filepath) values(@userid,@documenttype,@filepath);
select 'document uploaded successfully' as msg;
end;

create procedure sp_fetchadmindocuments
as
begin
select d.documentid,d.documenttype,d.userid,u.email,d.filepath from Admindocuments d INNER JOIN users u ON d.userid=u.userid;
end;


create procedure sp_deleteadmindocument
@documentid int
as
begin
delete from Admindocuments where documentid=@documentid;
end;



ALTER PROCEDURE sp_SaveEmployeeDocument
    @UserId INT,
    @DocumentName VARCHAR(200),
    @FilePath VARCHAR(500)
AS
BEGIN
    INSERT INTO EmployeeDocuments
    (
        UserId,
        DocumentName,
        FilePath
    )
    VALUES
    (
        @UserId,
        @DocumentName,
        @FilePath
    );

    SELECT 'Document Saved Successfully' AS Message;
END


alter PROCEDURE sp_DeleteEmployeeDocument
    @DocumentId INT
AS
BEGIN
    DELETE FROM EmployeeDocuments
    WHERE DocumentId = @DocumentId;
END

CREATE PROCEDURE sp_GetEmployeeDocuments
AS
BEGIN
    SELECT
        DocumentId,
        UserId,
        DocumentName,
        FilePath
       
    FROM EmployeeDocuments
  
END



CREATE PROCEDURE sp_fetchemployeedocuments
AS
BEGIN
    SELECT
        DocumentId,
        DocumentName,
        UserId,
        FilePath
    FROM EmployeeDocuments
    END;