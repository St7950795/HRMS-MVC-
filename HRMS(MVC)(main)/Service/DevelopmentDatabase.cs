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
        var accounts = new List<string>();
        foreach (var file in new[] { "01-Schema.sql", "02-Routines.sql", "03-Seed.sql" })
        {
            if (file == "03-Seed.sql")
            {
                foreach (var role in new[] { "Admin", "Manager", "Employee" })
                {
                    var password = Convert.ToBase64String(RandomNumberGenerator.GetBytes(18));
                    var salt = RandomNumberGenerator.GetBytes(16);
                    var hash = Rfc2898DeriveBytes.Pbkdf2(password, salt, 600000, HashAlgorithmName.SHA256, 32);
                    cmd.Parameters.AddWithValue("@" + role,
                        $"pbkdf2-sha256:{Convert.ToBase64String(salt)}:{Convert.ToBase64String(hash)}");
                    accounts.Add($"{role.ToLowerInvariant()}@example.invalid  {password}");
                }
            }
            var path = Path.Combine(app.Environment.ContentRootPath, "Database", file);
            var sql = await File.ReadAllTextAsync(path);
            foreach (var batch in Regex.Split(sql, @"(?im)^GO[ \t]*\r?$"))
            {
                if (string.IsNullOrWhiteSpace(batch)) continue;
                cmd.CommandText = batch;
                await cmd.ExecuteNonQueryAsync();
            }
        }

        var folder = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "HRMS");
        Directory.CreateDirectory(folder);
        var credentials = Path.Combine(folder, $"{name}-demo.txt");
        await File.WriteAllLinesAsync(credentials, accounts);
        await transaction.CommitAsync();
        app.Logger.LogInformation("Local demo sign-in details saved to {File}", credentials);
    }
}

