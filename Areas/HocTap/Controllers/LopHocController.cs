using EduConnect.Mvc.Areas.HocTap.Services;
using EduConnect.Mvc.Areas.DanhGia.Services;
using EduConnect.Mvc.Controllers;
using EduConnect.Mvc.Models;
using Microsoft.AspNetCore.Mvc;
namespace EduConnect.Mvc.Areas.HocTap.Controllers;

[Area("HocTap")]
public sealed class LopHocController(LopHocService service, BaiTapService tasks, TinNhanService chat, TienDoService progress) : BaseController
{
    public async Task<IActionResult> Index(string muc = "DangHoatDong", int trang = 1)
    {
        ViewBag.Invitations = await service.LoiMoiAsync();
        var page = await service.TrangAsync(muc, trang);
        ViewBag.Filter = page.Filter;
        return View(page.Items);
    }

    [HttpGet]
    public async Task<IActionResult> MoiThanhVien(Guid id, string email)
        => View(await service.TimNguoiDuocMoiAsync(id, email));

    [HttpGet]
    public async Task<IActionResult> LoiMoi(Guid id)
        => View((await service.LoiMoiAsync()).FirstOrDefault(x => x.Id == id));

    [HttpPost]
    public async Task<IActionResult> PhanHoiLoiMoi(Guid id, bool agree, string rowVersion)
    {
        await service.PhanHoiLoiMoiAsync(id, agree, rowVersion);
        Success(agree ? "Bạn đã đồng ý lời mời. Đang chờ gia sư duyệt quyền tham gia." : "Bạn đã từ chối lời mời.");
        return RedirectToAction(nameof(Index));
    }
    public async Task<IActionResult> ChiTiet(Guid id, string tab = "overview", string? month = null, string? state = null, DateOnly? week = null, DateTimeOffset? tuNgay = null, DateTimeOffset? denNgay = null, int trang = 1)
    {
        ValidateInput();
        var c = await service.ChiTietAsync(id);
        if (tab == "assignments")
            return RedirectToAction(nameof(ChiTiet), new
            {
                id,
                tab = "lessons"
            });
        ViewBag.Tab = tab;
        ViewBag.Month = month;
        ViewBag.State = state;
        var schedules = new List<LichHoc>();
        if (tab == "lessons")
            schedules = await service.LocBuoiAsync(id, month, state);
        else if (tab is "overview" or "schedule")
            schedules = await service.LichAsync(id);
        ViewBag.Schedules = schedules;
        ViewBag.Records = tab is "overview" or "schedule" or "lessons"
            ? await service.BuoiAsync(id) : new List<BuoiHoc>();
        if (tab == "schedule")
            ViewBag.Week = EduConnect.Mvc.Areas.HocTap.ViewModels.LichTuanViewModel.Tao(c,
                ViewBag.Schedules, ViewBag.Records, week, DateTimeOffset.UtcNow);
        ViewBag.Tasks = tab == "lessons" ? (await tasks.LayAsync(id)).Where(x => x.BuoiHocId == null).ToList() : new List<BaiTapGiao>();
        if (tab == "chat")
            ViewBag.Chat = await chat.TheoLopAsync(id);
        if (tab == "overview")
        {
            ViewBag.Cancellations = await service.HuyAsync(id);
            if (c.TrangThai == "DaKetThuc")
                ViewBag.MyReview = await service.DanhGiaDaGuiAsync(id);
        }
        if (tab == "overview")
            ViewBag.Progress = await progress.LayAsync(id, tuNgay, denNgay, trang);
        return View(c);
    }
    public async Task<IActionResult> ThanhVien(Guid id)
    {
        ViewBag.Class = await service.ChiTietAsync(id);
        ViewBag.Invitable = await service.NguoiDuocMoiAsync(id);
        return View(await service.ThanhVienAsync(id));
    }
    [HttpGet]
    public async Task<IActionResult> HuyKetNoi(Guid id)
    {
        var lop = await service.ChiTietAsync(id);
        ViewBag.Cancellations = await service.HuyAsync(id);
        return View(lop);
    }
    [HttpGet]
    public async Task<IActionResult> LichSuQuyen(Guid member)
        => View(await service.LichSuQuyenAsync(member));
    [HttpPost]
    public async Task<IActionResult> DeNghi(Guid id, string email)
    {
        await service.DeNghiAsync(id, email);
        Success("Đã gửi lời mời. Người nhận cần đồng ý trước khi gia sư duyệt.");
        return RedirectToAction(nameof(ThanhVien), new
        {
            id
        });
    }
    [HttpPost]
    public async Task<IActionResult> Duyet(Guid id, Guid member, string action, string permission, string rowVersion, bool choPhepNopBai = false)
    {
        await service.DuyetAsync(member, action, permission, rowVersion, choPhepNopBai);
        Success();
        return RedirectToAction(nameof(ThanhVien), new
        {
            id
        });
    }
    [HttpPost]
    public async Task<IActionResult> KetThuc(Guid id, string rowVersion)
    {
        await service.KetThucAsync(id, rowVersion);
        Success();
        return RedirectToAction(nameof(ChiTiet), new
        {
            id
        });
    }
    [HttpPost]
    public async Task<IActionResult> YeuCauHuy(Guid id, string reason, string rowVersion)
    {
        await service.YeuCauHuyAsync(id, reason, rowVersion, HttpContext.RequestAborted);
        Success();
        return RedirectToAction(nameof(ChiTiet), new
        {
            id
        });
    }
    [HttpPost]
    public async Task<IActionResult> PhanHoiHuy(Guid id, Guid request, bool agree, string rowVersion)
    {
        await service.PhanHoiHuyAsync(request, agree, rowVersion, HttpContext.RequestAborted);
        Success();
        return RedirectToAction(nameof(ChiTiet), new
        {
            id
        });
    }
    [HttpPost]
    public async Task<IActionResult> XacNhanKetThuc(Guid maYeuCau, byte[] rowVersion)
    {
        ValidateInput();
        var actor = await HttpContext.RequestServices.GetRequiredService<EduConnect.Mvc.Infrastructure.NguoiDungHienTaiService>().HienTaiAsync(HttpContext.RequestAborted);
        (await service.XacNhanKetThucAsync(maYeuCau, rowVersion, actor.Id, HttpContext.RequestAborted)).BaoLoiNeuThatBai();
        Success();
        return RedirectToAction(nameof(Index));
    }
}
