using Microsoft.Data.SqlClient;
using System.Data;

namespace HRMS_MVC__main_.Service;

public sealed class HrmsDatabase(IConfiguration configuration)
{
    public SqlConnection Open()
    {
        var connection = new SqlConnection(configuration.GetConnectionString("Hrms"));
        try { connection.Open(); return connection; }
        catch { connection.Dispose(); throw; }
    }

    public static SqlCommand Procedure(string name, SqlConnection connection, SqlTransaction? transaction = null)
        => new(name, connection, transaction) { CommandType = CommandType.StoredProcedure };
}
