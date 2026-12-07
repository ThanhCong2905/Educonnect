using System.Text;
using EduConnect.Mvc.Models;
using Microsoft.AspNetCore.Identity;

namespace EduConnect.Mvc.Infrastructure;

public sealed class MatKhauValidator(IConfiguration configuration) : IPasswordValidator<TaiKhoan>
{
    private static readonly HashSet<string> Common = new(StringComparer.OrdinalIgnoreCase)
    {
        "123456789012345", "1234567890123456", "passwordpassword", "password123456789",
        "qwertyuiopasdfgh", "qwertyuiopasdfghjkl", "iloveyouiloveyou", "letmeinletmeinletmein",
        "thisisapassword", "correct horse battery staple"
    };

    public Task<IdentityResult> ValidateAsync(UserManager<TaiKhoan> manager, TaiKhoan user, string? password)
    {
        var length = password?.EnumerateRunes().Count() ?? 0;
        if (length is < 15 or > 64)
            return Task.FromResult(Failure("Mật khẩu cần từ 15 đến 64 ký tự. Bạn có thể dùng một câu dễ nhớ."));

        var blocked = Common.Contains(password!);
        var blocklist = configuration["Authentication:PasswordBlocklistFile"];
        if (!blocked && !string.IsNullOrWhiteSpace(blocklist))
            blocked = File.ReadLines(blocklist).Any(line => string.Equals(line, password, StringComparison.OrdinalIgnoreCase));
        return Task.FromResult(blocked
            ? Failure("Mật khẩu này quá phổ biến hoặc có trong danh sách đã lộ. Hãy chọn mật khẩu khác.")
            : IdentityResult.Success);
    }

    private static IdentityResult Failure(string message)
        => IdentityResult.Failed(new IdentityError { Code = "PasswordPolicy", Description = message });
}

public sealed class LoiTaiKhoan : IdentityErrorDescriber
{
    public override IdentityError DuplicateEmail(string email) => new() { Code = nameof(DuplicateEmail), Description = "Email đã được đăng ký." };
    public override IdentityError DuplicateUserName(string userName) => new() { Code = nameof(DuplicateUserName), Description = "Email đã được đăng ký." };
    public override IdentityError InvalidEmail(string? email) => new() { Code = nameof(InvalidEmail), Description = "Email chưa đúng định dạng." };
    public override IdentityError InvalidToken() => new() { Code = nameof(InvalidToken), Description = "Liên kết đã hết hạn hoặc đã được sử dụng. Hãy yêu cầu liên kết mới." };
    public override IdentityError ConcurrencyFailure() => new() { Code = nameof(ConcurrencyFailure), Description = "Tài khoản vừa thay đổi. Vui lòng thử lại." };
    public override IdentityError DefaultError() => new() { Code = nameof(DefaultError), Description = "Chưa thể cập nhật tài khoản. Vui lòng thử lại sau." };
    public override IdentityError PasswordMismatch() => new() { Code = nameof(PasswordMismatch), Description = "Mật khẩu hiện tại chưa đúng." };
    public override IdentityError InvalidUserName(string? userName) => new() { Code = nameof(InvalidUserName), Description = "Email đăng nhập chưa hợp lệ." };
    public override IdentityError UserAlreadyHasPassword() => new() { Code = nameof(UserAlreadyHasPassword), Description = "Tài khoản đã có mật khẩu. Hãy dùng chức năng đổi mật khẩu." };
    public override IdentityError UserLockoutNotEnabled() => new() { Code = nameof(UserLockoutNotEnabled), Description = "Tài khoản chưa được thiết lập chức năng khóa đăng nhập." };
    public override IdentityError UserAlreadyInRole(string role) => new() { Code = nameof(UserAlreadyInRole), Description = "Tài khoản đã có vai trò này." };
    public override IdentityError UserNotInRole(string role) => new() { Code = nameof(UserNotInRole), Description = "Tài khoản không có vai trò được chọn." };
    public override IdentityError InvalidRoleName(string? role) => new() { Code = nameof(InvalidRoleName), Description = "Vai trò chưa hợp lệ." };
    public override IdentityError DuplicateRoleName(string role) => new() { Code = nameof(DuplicateRoleName), Description = "Vai trò đã tồn tại." };
    public override IdentityError LoginAlreadyAssociated() => new() { Code = nameof(LoginAlreadyAssociated), Description = "Phương thức đăng nhập này đã được liên kết với tài khoản khác." };
    public override IdentityError RecoveryCodeRedemptionFailed() => new() { Code = nameof(RecoveryCodeRedemptionFailed), Description = "Mã khôi phục chưa đúng hoặc đã được sử dụng." };
    public override IdentityError PasswordTooShort(int length) => new() { Code = nameof(PasswordTooShort), Description = $"Mật khẩu phải có ít nhất {length} ký tự." };
    public override IdentityError PasswordRequiresUniqueChars(int count) => new() { Code = nameof(PasswordRequiresUniqueChars), Description = $"Mật khẩu phải có ít nhất {count} ký tự khác nhau." };
    public override IdentityError PasswordRequiresNonAlphanumeric() => new() { Code = nameof(PasswordRequiresNonAlphanumeric), Description = "Mật khẩu cần có ký tự đặc biệt." };
    public override IdentityError PasswordRequiresDigit() => new() { Code = nameof(PasswordRequiresDigit), Description = "Mật khẩu cần có chữ số." };
    public override IdentityError PasswordRequiresLower() => new() { Code = nameof(PasswordRequiresLower), Description = "Mật khẩu cần có chữ thường." };
    public override IdentityError PasswordRequiresUpper() => new() { Code = nameof(PasswordRequiresUpper), Description = "Mật khẩu cần có chữ hoa." };
}
