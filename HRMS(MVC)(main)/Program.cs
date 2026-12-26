using HRMS.Interface;
using HRMS.Service;
using HRMS_MVC__main_.Interface;
using HRMS_MVC__main_.Service;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllersWithViews(o => o.Filters.Add(new AutoValidateAntiforgeryTokenAttribute()));

// Services
builder.Services.AddScoped<ILoginService, LoginService>();
builder.Services.AddScoped<IManagerLeaveService, ManagerLeaveService>();
builder.Services.AddScoped<IManagerTimeSheet, ManagerTimeSheetService>();
builder.Services.AddScoped<IEmployeeLeaveService, EmployeeLeaveService>();
builder.Services.AddScoped<IEmployeeDepartmentLeaveService, EmployeeDepartmentLeaveService>();
builder.Services.AddScoped<IEmployeeAttendanceService, EmployeeAttendanceService>();
builder.Services.AddScoped<IEmployeeTimesheetService, EmployeeTimesheetService>();
builder.Services.AddScoped<IEmployeePayslipService, EmployeePayslipService>();
builder.Services.AddScoped<IAdminLeaveTypeService, AdminLeaveTypeService>();
builder.Services.AddScoped<IAdminAllocateLeaveService, AdminAllocateLeaveService>();
builder.Services.AddScoped<IAdminDepartmentLeaveService, AdminDepartmentLeaveService>();
builder.Services.AddScoped<IAdminLeaveSettingService, AdminLeaveSettingService>();
builder.Services.AddScoped<IAdminAttendanceService, AdminAttendanceService>();
builder.Services.AddScoped<IAdminTimesheetService, AdminTimesheetService>();
builder.Services.AddScoped<IAdminEmployeeSalaryService, AdminEmployeeSalaryService>();
builder.Services.AddScoped<IMasterPayrollService, MasterPayrollService>();
builder.Services.AddScoped<IAdminEmployeeSalaryListService, AdminEmployeeSalaryListService>();
builder.Services.AddScoped<IAdminGeneratePayslipService, AdminGeneratePayslipService>();
builder.Services.AddScoped<IAdminTransactionHistoryService, AdminTransactionHistoryService>();

// Cache & Session
builder.Services.AddMemoryCache();
builder.Services.AddSingleton<SessionStore>();
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromMinutes(30);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
    options.Cookie.SameSite = SameSiteMode.Lax;
});

// Authentication
var auth = builder.Services.AddAuthentication("HRMS").AddCookie("HRMS", options =>
{
    options.LoginPath = "/Account/Login";
    options.ExpireTimeSpan = TimeSpan.FromMinutes(30);
    options.Cookie.HttpOnly = true;
    options.Cookie.SameSite = SameSiteMode.Lax;
    options.Events.OnRedirectToAccessDenied = context =>
    {
        context.Response.StatusCode = 403;
        return Task.CompletedTask;
    };
    options.Events.OnValidatePrincipal = async context =>
    {
        var user = context.Principal!;
        var service = context.HttpContext.RequestServices.GetRequiredService<ILoginService>();
        var account = await service.FindAsync(user.FindFirstValue("email")!);
        if (account == null || account.Id.ToString() != user.FindFirstValue(ClaimTypes.NameIdentifier)
            || !user.IsInRole(account.Role))
        {
            context.RejectPrincipal();
        }
    };
});

builder.Services.AddOptions<CookieAuthenticationOptions>("HRMS")
    .Configure<SessionStore>((options, store) => options.SessionStore = store);

// Google External Login (optional)
var id = builder.Configuration["HRMS_GOOGLE_CLIENT_ID"];
var secret = builder.Configuration["HRMS_GOOGLE_CLIENT_SECRET"];
if (!string.IsNullOrWhiteSpace(id) && !string.IsNullOrWhiteSpace(secret))
{
    auth.AddCookie("External", o => o.ExpireTimeSpan = TimeSpan.FromMinutes(5))
        .AddGoogle(options =>
        {
            options.ClientId = id;
            options.ClientSecret = secret;
            options.SignInScheme = "External";
            options.Events.OnCreatingTicket = context =>
            {
                if (context.User.TryGetProperty("verified_email", out var verified) && verified.GetBoolean())
                    context.Identity!.AddClaim(new Claim("verified", "true"));
                return Task.CompletedTask;
            };
            options.Events.OnRemoteFailure = context =>
            {
                context.HandleResponse();
                context.Response.Redirect("/Account/Login?failed=true");
                return Task.CompletedTask;
            };
        });
}

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    await DevelopmentDatabase.InitializeAsync(app);
}
else
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseAuthentication();
app.UseAuthorization();
app.UseSession();

app.MapControllerRoute("default", "{controller=Account}/{action=Login}/{id?}");

app.Run();