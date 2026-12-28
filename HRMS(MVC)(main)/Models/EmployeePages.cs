using System.Data;

namespace HRMS_MVC__main_.Models;

public record Entry(string Name, string Status, string? Department = null);
public record SetupPage(string Kind, IEnumerable<Entry> Entries, DataTable? Departments = null);
public record DirectoryPage(bool Grid, string? Query, List<DataRow> Rows);
public record DetailsPage(DataTable People, DataRow? Employee);
