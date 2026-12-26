# Run HRMS in Visual Studio

1. Install Visual Studio with ASP.NET and web development, the .NET 10 SDK and SQL Server Express LocalDB. LocalDB is under Individual components in Visual Studio Installer.
2. Open HRMS(MVC)(main).slnx, select the http or https profile and press F5. The first run creates and seeds the local database. No PowerShell or SSMS steps are required.
3. Sign in with an email and password from [DemoAccounts.txt](DemoAccounts.txt). For Admin, enter `admin@gmail.com` and password `123` in the local email sign-in form. The first three lines are Admin, Manager and Employee. The other four accounts are also employees.

The seven original Pulse360 email addresses and the shared demo password `123` are public. Each line in DemoAccounts.txt corresponds to the demo user ID starting at 1. Keep the lines in order. Use them only with the local demo. Never reuse them, expose the demo to the internet or connect it to private HR data. Each installation generates fresh salts for the password hashes. Use email and password for these demo accounts. Leave Google OAuth unconfigured for the demo.

## Existing databases

Development uses Windows authentication on (localdb)\MSSQLLocalDB. The app creates Pulse360_FinalDb if missing. It leaves nonempty databases and existing passwords alone.

If you ran an earlier version, change only the database name in appsettings.Development.json to an unused name such as Pulse360_TeamDemo and press F5. This gives you the shared logins without deleting your old database. The initializer handles Pulse360_ names followed by 1 to 90 letters, digits or underscores on the default LocalDB instance in Development only.

If startup fails, check Visual Studio Output for SQL errors and verify LocalDB is installed. Schema, routines and data are installed in a transaction so failed installations can be retried. Setup.ps1 is optional. The seed script requires parameters and cannot run by itself.

## Snapshot contents

The snapshot has 65 tables, 221 stored procedures, two functions and 297 rows. Each clone has an independent database. Changes do not sync across machines.

The data preserves project and task assignments, statuses and row counts. Email addresses are preserved. Names, free text, identifiers, dates and working hours have been sanitized. Private records such as payroll, banking, family, performance and employment actions use fictional examples. Document and payslip rows are placeholders without original files. No source passwords or credential hashes are distributed. Date-based dashboard totals may differ from the source.

## SQL reference files and ticket procedures

The 28 original scripts are archived in [Reference](Reference) with their original folder structure. Do not run that folder as a batch. It contains alternate schemas, sample data, submitted drafts and duplicate procedure definitions. Both setup methods run only 01-Schema.sql, 02-Routines.sql and 03-Seed.sql.

The installed procedures use the top-level Reference/Tickets_Procedures.sql definitions where submitted versions differ. GetTicketCategories and InsertTicketCategory use dbo.Categories. Pass the signed-in user's ID as @ActorId for AssignTicketByAdmin, AssignTicketByManager and GetAssignableEmployees, and as @AdminId for InsertTicketByAdmin. Maithali's submitted procedures are installed under the HrmsFm_ prefix.

If an older database already exists, select a new unused database name as described above to install these definitions. Existing databases are never reset or migrated on launch.
