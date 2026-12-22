# Run HRMS in Visual Studio

1. Install Visual Studio with ASP.NET and web development, the .NET 10 SDK and SQL Server Express LocalDB. LocalDB is available under Individual components in Visual Studio Installer.
2. Open HRMS(MVC)(main).slnx, choose the http or https profile and press F5.
3. On a fresh database, paste %LOCALAPPDATA%\HRMS\Pulse360_FinalDb-demo.txt into the File Explorer address bar. Use an email and its password from that file to sign in as Admin, Manager or Employee. Google sign-in is unavailable for demo users.

No PowerShell or SSMS steps are required. The demo file contains plaintext passwords. Keep it private and delete it after saving the credentials securely.

## Existing databases

The Development profiles use Windows authentication on (localdb)\MSSQLLocalDB. The app creates Pulse360_FinalDb if missing and installs the schema, routines and demo data in a transaction only when the database is empty. Existing databases with user objects are left alone. Use your existing credentials in that case.

For a separate fresh demo, change the database name in appsettings.Development.json to an unused name such as Pulse360_Demo and restart. The password filename follows the database name. The initializer only handles Pulse360_ names followed by 1 to 90 letters, digits or underscores on the default LocalDB instance. It never runs outside Development.

If startup fails, check Visual Studio Output for the SQL error and verify LocalDB is installed for the Windows account running Visual Studio. Failed SQL installation rolls back and can be retried by pressing F5.

Setup.ps1 remains available for manual provisioning. The seed script requires password parameters and cannot run by itself.
