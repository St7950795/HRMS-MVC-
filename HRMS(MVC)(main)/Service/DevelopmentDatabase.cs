using Microsoft.Data.SqlClient;
using System.Security.Cryptography;
using System.Text.RegularExpressions;

namespace HRMS_MVC__main_.Service;

internal static class DevelopmentDatabase
{
    public static async Task InitializeAsync(WebApplication app)
    {
        var settings = new SqlConnectionStringBuilder(app.Configuration.GetConnectionString("Hrms"));
        var name = settings.InitialCatalog;
        if (!settings.DataSource.Equals(@"(localdb)\MSSQLLocalDB", StringComparison.OrdinalIgnoreCase)
            || !settings.IntegratedSecurity || settings.AttachDBFilename.Length != 0
            || !Regex.IsMatch(name, @"\APulse360_[a-zA-Z0-9_]{1,90}\z")) return;

        settings.InitialCatalog = "master";
        settings.ConnectTimeout = 45;
        settings.Pooling = false; // Release the session lock when setup finishes.
        await using var db = new SqlConnection(settings.ConnectionString);
        try { await db.OpenAsync(); }
        catch (SqlException e)
        {
            throw new InvalidOperationException("Cannot open MSSQLLocalDB. Check SQL Server Express LocalDB in Visual Studio Installer > Individual components.", e);
        }

        await using var cmd = db.CreateCommand();
        cmd.CommandTimeout = 90;
        cmd.CommandText = $"""
            DECLARE @result int;
            EXEC @result = sys.sp_getapplock @Resource = N'HRMS_{name}', @LockMode = 'Exclusive',
                @LockOwner = 'Session', @LockTimeout = 60000;
            IF @result < 0 THROW 51000, 'Timed out waiting for HRMS setup.', 1;
            IF DB_ID(N'{name}') IS NULL CREATE DATABASE [{name}];
            """;
        await cmd.ExecuteNonQueryAsync();
        await db.ChangeDatabaseAsync(name);
        cmd.CommandText = "SELECT COUNT(*) FROM sys.objects WHERE is_ms_shipped = 0";
        if ((int)(await cmd.ExecuteScalarAsync())! != 0) return;

        app.Logger.LogInformation("Initializing development database {Database}", name);
        using var transaction = db.BeginTransaction();
        cmd.Transaction = transaction;
        var directory = Path.Combine(app.Environment.ContentRootPath, "Database");
        foreach (var file in new[] { "01-Schema.sql", "02-Routines.sql", "03-Seed.sql" })
        {
            if (file == "03-Seed.sql")
            {
                var lines = await File.ReadAllLinesAsync(Path.Combine(directory, "DemoAccounts.txt"));
                if (lines.Length != 7) throw new InvalidDataException("Expected seven demo accounts.");
                for (var i = 0; i < lines.Length; i++)
                {
                    var fields = lines[i].Split(' ', StringSplitOptions.RemoveEmptyEntries);
                    cmd.Parameters.AddWithValue($"@Email{i + 1}", fields[0]);
                    var password = fields[1];
                    var salt = RandomNumberGenerator.GetBytes(16);
                    var hash = Rfc2898DeriveBytes.Pbkdf2(password, salt, 600000, HashAlgorithmName.SHA256, 32);
                    cmd.Parameters.AddWithValue($"@Password{i + 1}",
                        $"pbkdf2-sha256:{Convert.ToBase64String(salt)}:{Convert.ToBase64String(hash)}");
                }
            }
            var path = Path.Combine(directory, file);
            var sql = await File.ReadAllTextAsync(path);
            foreach (var batch in Regex.Split(sql, @"(?im)^GO[ \t]*\r?$"))
            {
                if (string.IsNullOrWhiteSpace(batch)) continue;
                cmd.CommandText = batch;
                await cmd.ExecuteNonQueryAsync();
            }
        }

        await transaction.CommitAsync();
        app.Logger.LogInformation("Local demo sign-in details are in Database/DemoAccounts.txt");
    }
}
