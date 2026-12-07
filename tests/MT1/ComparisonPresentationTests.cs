using System.Net;
using System.Text.RegularExpressions;
using EduConnect.Mvc.Areas.TimKiem.Controllers;
using EduConnect.Mvc.Areas.TimKiem.ViewModels;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Abstractions;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.AspNetCore.Mvc.Razor;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.AspNetCore.Mvc.ViewFeatures;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using Xunit;

public sealed class ComparisonPresentationTests
{
    [Theory]
    [InlineData(500, 500, 400, 0)]
    [InlineData(500, 400, 300, 1)]
    [InlineData(496, 495, 400, 0)]
    [InlineData(500, 0, 0, 0)]
    [InlineData(500, 400, 0, 0)]
    [InlineData(0, 0, 0, 0)]
    public async Task Rating_highlight_requires_one_visible_leader_and_complete_ratings(int first, int second, int third, int expected)
    {
        var rows = Candidates();
        foreach (var (row, score) in rows.Zip(new[] { first, second, third }))
        {
            row.DiemDanhGia = score > 0 ? score / 100m : null;
            row.SoDanhGia = score > 0 ? 10 : 0;
        }
        var html = await Render(rows);
        Assert.Equal(expected, Occurrences(html, "<span>Đánh giá cao nhất</span>"));
        var ratingRow = Regex.Match(html, "<th scope=\"row\">Đánh giá</th>(.*?)</tr>", RegexOptions.Singleline).Groups[1].Value;
        Assert.Equal(expected, Occurrences(ratingRow, "comparison-best"));
    }

    [Theory]
    [InlineData(5, 5, 3, 0)]
    [InlineData(6, 5, 0, 1)]
    [InlineData(0, 0, 0, 0)]
    public async Task Learner_highlight_is_omitted_for_a_tie_or_no_connections(int first, int second, int third, int expected)
    {
        var rows = Candidates();
        foreach (var (row, count) in rows.Zip(new[] { first, second, third }))
            row.SoBenHoc = count;
        Assert.Equal(expected, Occurrences(await Render(rows), "<span>Nhiều bên học nhất</span>"));
    }

    [Theory]
    [InlineData(3, 3, 2, 0)]
    [InlineData(4, 3, 2, 1)]
    [InlineData(0, 0, 0, 0)]
    public async Task Match_highlight_is_omitted_for_a_tie_or_no_match(int first, int second, int third, int expected)
    {
        var rows = Candidates();
        foreach (var (row, rank) in rows.Zip(new[] { first, second, third }))
            row.MucPhuHop = rank;
        Assert.Equal(expected, Occurrences(await Render(rows), "<span>Khớp nhu cầu nhất</span>"));
    }

    [Fact]
    public async Task No_badge_container_or_review_count_highlight_is_shown_without_a_distinction()
    {
        var rows = Candidates();
        foreach (var (row, count) in rows.Zip(new[] { 20, 10, 5 }))
        {
            row.DiemDanhGia = 5;
            row.SoDanhGia = count;
        }
        var html = await Render(rows);
        Assert.DoesNotContain("comparison-badges", html);
        Assert.DoesNotContain("comparison-best", html);
        Assert.DoesNotContain("Được đánh giá nhiều nhất", html);
        Assert.Contains("20 đánh giá", html);
    }

    private static List<UngVienViewModel> Candidates() => Enumerable.Range(1, 3)
        .Select(index => new UngVienViewModel { Id = Guid.NewGuid(), HoTen = $"Gia sư {index}", LoaiNguoi = "GiaSu" }).ToList();

    [Fact]
    public async Task Learning_request_comparison_does_not_show_poster_ratings()
    {
        var rows = Candidates();
        foreach (var row in rows)
        {
            row.LoaiNguoi = "HocSinh";
            row.SoDanhGia = 10;
            row.DiemDanhGia = row == rows[0] ? 5 : 4;
        }
        var html = await Render(rows);
        Assert.DoesNotContain("Đánh giá người đăng", html);
        Assert.DoesNotContain("Đánh giá cao nhất", html);
        Assert.DoesNotContain("rating-stars", html);
        Assert.Contains("<th scope=\"row\">Mục tiêu</th>", html);
    }

    private static int Occurrences(string html, string text) => html.Split(text, StringSplitOptions.None).Length - 1;

    private static async Task<string> Render(List<UngVienViewModel> rows)
    {
        var builder = WebApplication.CreateBuilder(new WebApplicationOptions
        {
            ApplicationName = typeof(TimKiemController).Assembly.GetName().Name,
            EnvironmentName = "Testing"
        });
        builder.Services.AddControllersWithViews().AddApplicationPart(typeof(TimKiemController).Assembly);
        await using var app = builder.Build();
        using var scope = app.Services.CreateScope();
        var services = scope.ServiceProvider;
        var http = new DefaultHttpContext { RequestServices = services };
        var action = new ActionContext(http, new RouteData(), new ActionDescriptor());
        var view = services.GetRequiredService<IRazorViewEngine>().GetView(null, "/Areas/TimKiem/Views/TimKiem/SoSanh.cshtml", false);
        Assert.True(view.Success, string.Join(", ", view.SearchedLocations ?? []));
        var data = new ViewDataDictionary<List<UngVienViewModel>>(new EmptyModelMetadataProvider(), new ModelStateDictionary()) { Model = rows };
        var temp = new TempDataDictionary(http, services.GetRequiredService<ITempDataProvider>());
        using var output = new StringWriter();
        await view.View.RenderAsync(new ViewContext(action, view.View, data, temp, output, new HtmlHelperOptions()));
        return WebUtility.HtmlDecode(output.ToString());
    }
}
