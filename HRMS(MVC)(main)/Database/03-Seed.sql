-- Parameters supplied by Setup.ps1. Only run against a new development database.
SET IDENTITY_INSERT dbo.[Role] ON;
INSERT dbo.[Role] (RoleId, RoleName, Status)
VALUES (3,'Admin','Active'), (8,'Manager','Active'), (10,'Employee','Active');
SET IDENTITY_INSERT dbo.[Role] OFF;

INSERT dbo.[User] (FirstName, LastName, Email, PasswordHash, PhoneNumber, RoleId,
    DateOfJoining, DateOfBirth, Gender, Address, AboutEmployee, ProfilePicture, Status)
SELECT 'Demo', RoleName, LOWER(RoleName) + '@example.invalid', 'disabled', '', RoleId,
    '20240101', '19900101', '', '', '', '', 'Active'
FROM dbo.[Role] WHERE RoleId IN (3,8,10);

INSERT dbo.HrmsPasswordCredentials (UserId, Email, PasswordHash)
SELECT UserId, Email, CASE RoleId WHEN 3 THEN @Admin WHEN 8 THEN @Manager WHEN 10 THEN @Employee END
FROM dbo.[User] WHERE Email IN ('admin@example.invalid','manager@example.invalid','employee@example.invalid');
IF @@ROWCOUNT <> 3 THROW 51000, 'Expected three development accounts.', 1;
