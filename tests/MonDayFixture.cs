using EduConnect.Mvc.Data;
using EduConnect.Mvc.Infrastructure;
using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;
using System.Text.RegularExpressions;

internal static class MonDayFixture
{
    public static void Add(AppDbContext db, HoSoGiaSuMonDay offer)
    {
        db.Add(offer);
        var numbers = Regex.Matches(offer.PhamViDay, @"\d+").Select(match => int.Parse(match.Value)).ToArray();
        var grades = offer.MatNaKhoi is > 0
            ? Enumerable.Range(1, 12).Where(grade => (offer.MatNaKhoi.Value & PhamViMonHoc.BitKhoi(grade)) != 0)
            : numbers.Length == 2 && (offer.PhamViDay.Contains('–') || offer.PhamViDay.Contains('-'))
                ? Enumerable.Range(numbers[0], numbers[1] - numbers[0] + 1) : numbers;
        db.AddRange(PhamViMonHoc.TaoPhamVi(offer.HoSoGiaSuId, offer.MonHocId, grades, offer.PhanKhoaHoc));
    }

    public static async Task SetAsync(AppDbContext db, HoSoGiaSuMonDay offer, params int[] grades)
    {
        db.RemoveRange(await db.Set<HoSoGiaSuPhamVi>()
            .Where(scope => scope.HoSoGiaSuId == offer.HoSoGiaSuId && scope.MonHocId == offer.MonHocId).ToListAsync());
        await db.SaveChangesAsync();
        db.AddRange(PhamViMonHoc.TaoPhamVi(offer.HoSoGiaSuId, offer.MonHocId, grades, offer.PhanKhoaHoc));
        await db.SaveChangesAsync();
    }
}
