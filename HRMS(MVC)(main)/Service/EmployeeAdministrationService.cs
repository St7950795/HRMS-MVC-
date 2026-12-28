#nullable disable
using System;
using System.Data;

namespace HRMS_MVC__main_.Service
{
    public sealed class EmployeeAdministrationService(HrmsDatabase database)
    {
        internal DataTable Roles() => Query("SELECT RoleName, Status FROM dbo.[Role] ORDER BY RoleName");

        internal DataTable Departments() => Query(
            "SELECT DepartmentId, Name FROM dbo.Departments WHERE Status = 'Active' ORDER BY Name");

        internal DataTable Designations() => Query(@"
            SELECT j.Name, d.Name AS Department, j.Status
            FROM dbo.Designations j JOIN dbo.Departments d ON d.DepartmentId = j.DepartmentId
            ORDER BY d.Name, j.Name");

        internal DataTable Employees() => Query(@"
            SELECT UserId, CONCAT(FirstName, ' ', LastName, ' (', Email, ')') AS DisplayName
            FROM dbo.[User] ORDER BY FirstName, LastName, UserId");

        internal DataTable Employee(int? id) => Query(@"
            SELECT u.UserId, CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
                   u.Email, u.PhoneNumber, u.Status, u.DateOfJoining, u.ReportingManager,
                   r.RoleName, d.Name AS Department, j.Name AS Designation
            FROM dbo.[User] u
            LEFT JOIN dbo.[Role] r ON r.RoleId = u.RoleId
            LEFT JOIN dbo.Departments d ON d.DepartmentId = u.DepartmentId
            LEFT JOIN dbo.Designations j ON j.DesignationId = u.DesignationtId
            WHERE @id IS NULL OR u.UserId = @id ORDER BY FullName, u.UserId", id);

        internal bool AddRole(string name, string createdBy) => Insert(@"
            INSERT dbo.[Role] (RoleName, Status, CreatedAt, CreatedBy)
            SELECT @name, 'Active', SYSDATETIME(), @createdBy
            WHERE NOT EXISTS (SELECT 1 FROM dbo.[Role] WITH (UPDLOCK, HOLDLOCK) WHERE RoleName = @name)",
            name, createdBy);

        internal bool AddDesignation(int departmentId, string name, string createdBy) => Insert(@"
            INSERT dbo.Designations (DepartmentId, Name, NoOfEmployee, Status, CreatedAt, CreatedBy)
            SELECT @id, @name, 0, 'Active', SYSDATETIME(), @createdBy
            WHERE EXISTS (SELECT 1 FROM dbo.Departments WHERE DepartmentId = @id AND Status = 'Active')
              AND NOT EXISTS (SELECT 1 FROM dbo.Designations WITH (UPDLOCK, HOLDLOCK)
                              WHERE DepartmentId = @id AND Name = @name)", name, createdBy, departmentId);

        private DataTable Query(string sql, int? id = null)
        {
            var rows = new DataTable();
            using (var connection = database.Open())
            using (var command = connection.CreateCommand())
            {
                command.CommandText = sql;
                command.Parameters.Add("@id", SqlDbType.Int).Value = (object)id ?? DBNull.Value;
                using (var reader = command.ExecuteReader())
                    rows.Load(reader);
            }

            return rows;
        }

        private bool Insert(string sql, string name, string createdBy, int? id = null)
        {
            using (var connection = database.Open())
            using (var command = connection.CreateCommand())
            {
                command.CommandText = sql;
                command.Parameters.Add("@name", SqlDbType.NVarChar, 150).Value = name;
                command.Parameters.Add("@createdBy", SqlDbType.NVarChar, 255).Value = createdBy;
                command.Parameters.Add("@id", SqlDbType.Int).Value = (object)id ?? DBNull.Value;
                return command.ExecuteNonQuery() == 1;
            }
        }
    }
}

