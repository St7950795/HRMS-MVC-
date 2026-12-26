using HRMS_MVC__main_.Models;
using HRMS_MVC__main_.Interface;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.Security.Claims;

namespace HRMS_MVC__main_.Controllers;

[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public class AccountController(ILoginService login, IAuthenticationSchemeProvider schemes,
    ILogger<AccountController> logger) : Controller
{
    [HttpGet]
    public IActionResult Login(bool failed = false)
    {
        if (User.Identity?.IsAuthenticated == true)
            return RedirectToAction(User.FindFirstValue(ClaimTypes.Role), "Dashboard");
        if (failed) ViewBag.Error = "Google sign-in failed. Please try again.";
        return View();
    }

    [HttpPost]
    public async Task<IActionResult> Login(LoginViewModel model)
    {
        if (!ModelState.IsValid) return ErrorView("Enter a valid email address and password.");
        try
        {
            var account = await login.SignInAsync(model.EmailAddress, model.Password);
            return await Complete(account, model.RememberMe);
        }
        catch (SqlException ex)
        {
            logger.LogError(ex, "HRMS login database unavailable");
            return ErrorView("Sign-in is temporarily unavailable.");
        }
    }

    [HttpGet]
    public async Task<IActionResult> Google()
    {
        if (await schemes.GetSchemeAsync("Google") == null)
            return ErrorView("Google sign-in is not configured. Use your email and password.");
        return Challenge(new AuthenticationProperties { RedirectUri = Url.Action(nameof(GoogleCallback)) }, "Google");
    }

    [HttpGet]
    public async Task<IActionResult> GoogleCallback()
    {
        if (await schemes.GetSchemeAsync("External") == null) return RedirectToAction(nameof(Login));
        var result = await HttpContext.AuthenticateAsync("External");
        await HttpContext.SignOutAsync("External");
        var email = result.Principal?.FindFirstValue(ClaimTypes.Email);
        if (result.Principal?.HasClaim("verified", "true") != true ||
            email?.EndsWith("@gmail.com", StringComparison.OrdinalIgnoreCase) != true)
            return ErrorView("A verified Gmail account is required.");
        return await Complete(await login.FindAsync(email), false);
    }

    private IActionResult ErrorView(string message)
    {
        ViewBag.Error = message;
        return View("Login");
    }

    private async Task<IActionResult> Complete(Account? account, bool remember)
    {
        if (account == null) return ErrorView("Invalid email or password.");
        var identity = new ClaimsIdentity(new Claim[] {
            new(ClaimTypes.NameIdentifier, account.Id.ToString()),
            new(ClaimTypes.Name, account.Name),
            new("email", account.Email),
            new(ClaimTypes.Role, account.Role)
        }, "HRMS");
        await HttpContext.SignInAsync("HRMS", new ClaimsPrincipal(identity),
            new AuthenticationProperties { IsPersistent = remember });
        return RedirectToAction(account.Role, "Dashboard");
    }

    [Authorize, HttpPost]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync("HRMS");
        return RedirectToAction(nameof(Login));
    }
}

