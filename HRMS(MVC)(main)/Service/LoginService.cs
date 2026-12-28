using HRMS_MVC__main_.Models;
using HRMS_MVC__main_.Interface;
using Microsoft.Data.SqlClient;
using System.Data;
using System.Security.Cryptography;

namespace HRMS_MVC__main_.Service;

public class LoginService(IConfiguration config) : ILoginService
{
    private SqlConnection Connection() => new(config.GetConnectionString("Hrms")
        ?? throw new InvalidOperationException("Configure ConnectionStrings:Hrms."));

    private static async Task OpenAsync(SqlConnection db)
    {
        try
        {
            await db.OpenAsync();
        }
        catch (SqlException ex) when (
            db.DataSource.StartsWith(@"(localdb)\", StringComparison.OrdinalIgnoreCase) &&
            ex.Number is 50 or -1983577846 or -2)
        {
            // LocalDB may still be starting. Wait out SqlClient's initial pool blocking period.
            await Task.Delay(TimeSpan.FromSeconds(6));
            await db.OpenAsync();
        }
    }

    public async Task<Account?> FindAsync(string email)
    {
        if (string.IsNullOrWhiteSpace(email) || email.Length > 256) return null;
        await using var db = Connection();
        await OpenAsync(db);
        using var cmd = new SqlCommand("dbo.Hrms_FindIdentity", db) { CommandType = CommandType.StoredProcedure };
        cmd.Parameters.Add("@email", SqlDbType.NVarChar, 256).Value = email.Trim();
        cmd.Parameters.Add("@id", SqlDbType.Int).Value = DBNull.Value;
        await using var reader = await cmd.ExecuteReaderAsync();
        if (!await reader.ReadAsync()) return null;
        var role = reader.GetString(3);
        if (role == "User") role = "Employee";
        if (role is not ("Admin" or "Manager" or "Employee")) return null;
        var account = new Account(reader.GetInt32(0), reader.GetString(1), reader.GetString(2), role, reader.IsDBNull(4) ? null : reader.GetInt32(4));
        return await reader.ReadAsync() ? null : account;
    }

    public async Task<Account?> SignInAsync(string email, string password)
    {
        if (string.IsNullOrEmpty(password) || password.Length > 1024) return null;
        var account = await FindAsync(email);
        if (account == null) return null;
        await using var db = Connection();
        await OpenAsync(db);
        using var cmd = new SqlCommand("dbo.Hrms_FindPasswordHash", db) { CommandType = CommandType.StoredProcedure };
        cmd.Parameters.Add("@email", SqlDbType.NVarChar, 256).Value = account.Email;
        cmd.Parameters.Add("@id", SqlDbType.Int).Value = account.Id;
        if (await cmd.ExecuteScalarAsync() is not string stored ||
            stored.Split(':') is not ["pbkdf2-sha256", var saltText, var hashText]) return null;
        try
        {
            var salt = Convert.FromBase64String(saltText);
            var hash = Convert.FromBase64String(hashText);
            if (salt.Length != 16 || hash.Length != 32) return null;
            var actual = Rfc2898DeriveBytes.Pbkdf2(password, salt, 600000, HashAlgorithmName.SHA256, 32);
            return CryptographicOperations.FixedTimeEquals(actual, hash) ? account : null;
        }
        catch (FormatException) { return null; }
    }
}
