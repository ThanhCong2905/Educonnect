using EduConnect.Mvc.Areas.NhuCau.Services;
using EduConnect.Mvc.Areas.NhuCau.ViewModels;
using EduConnect.Mvc.Controllers;
using EduConnect.Mvc.Infrastructure;
using Microsoft.AspNetCore.Mvc;
namespace EduConnect.Mvc.Areas.NhuCau.Controllers;

[Area("NhuCau")]
[Microsoft.AspNetCore.Authorization.Authorize(Roles = "HocSinh,PhuHuynh")]
public sealed class NhuCauController(NhuCauService service, NguoiDungHienTaiService current) : BaseController
{
    private async Task MonChoBieuMauAsync(NhuCauInput model)
    {
        var me = await current.HienTaiAsync();
        var subjects = await service.MonDuocChonAsync();
        ViewData["AllowOtherSubjects"] = me.LoaiNguoi != "GiaSu";
        if (me.LoaiNguoi != "GiaSu" && model.MonHocIds.Count > 0)
            subjects.AddRange((await service.MonTenAsync()).Where(x => model.MonHocIds.Contains(x.Id)));
        ViewBag.Subjects = subjects.DistinctBy(x => x.Id).ToList();
    }
    public async Task<IActionResult> Index(string state = "DangMo")
    {
        Rules.Check(state is "DangMo" or "DaDong" or "BanNhap", "Trạng thái nhu cầu không hợp lệ.");
        ViewData["SelectedNeedState"] = state;
        if ((await current.HienTaiAsync()).LoaiNguoi == "GiaSu")
            return RedirectToAction("Sua", "HoSoGiaSu");
        ViewBag.Subjects = await service.MonTenAsync();
        ViewBag.Linked = await service.DaKetNoiAsync();
        ViewBag.Slots = await service.LichRanhAsync();
        ViewBag.Moderation = await service.KiemDuyetAsync();
        return View(await service.LayAsync());
    }
    [HttpGet]
    public async Task<IActionResult> Tao()
    {
        Rules.Check((await current.HienTaiAsync()).LoaiNguoi is "HocSinh" or "PhuHuynh", "Mở Hồ sơ của tôi để quản lý môn dạy.", 403);
        var model = new NhuCauInput();
        await MonChoBieuMauAsync(model);
        return View("Tao", model);
    }

    [HttpGet]
    public async Task<IActionResult> Sua(Guid? id)
    {
        if (!ModelState.IsValid || id == null || id == Guid.Empty)
            return NotFound();
        var result = await service.LayDeSuaAsync(id.Value);
        if (!result.ThanhCong)
        {
            if (result.MaTrangThai == StatusCodes.Status404NotFound)
                return NotFound();
            return StatusCode(result.MaTrangThai, result.ThongBao);
        }
        var model = result.DuLieu;
        ViewBag.ModerationInfo = (await service.KiemDuyetAsync()).GetValueOrDefault(id.Value);
        await MonChoBieuMauAsync(model);
        if (model.MonHocIds.Count > 0)
            model.ChonMonKhac = false;
        return View(model);
    }
    [HttpPost]
    public Task<IActionResult> TaoNhuCauHoc(TaoNhuCauBenHocViewModel vm)
        => LuuBieuMauAsync(vm, async () => await service.TaoNhuCauHocAsync(vm,
            (await current.HienTaiAsync()).Id, HttpContext.RequestAborted));

    [HttpPost]
    public Task<IActionResult> CapNhat(Guid maNhuCau, TaoNhuCauBenHocViewModel vm)
    {
        vm.MaNhuCau ??= maNhuCau;
        return LuuBieuMauAsync(vm, async () => await service.CapNhatAsync(maNhuCau, vm,
            vm.RowVersion ?? [], (await current.HienTaiAsync()).Id, HttpContext.RequestAborted));
    }

    private async Task<IActionResult> LuuBieuMauAsync(TaoNhuCauBenHocViewModel vm, Func<Task<KetQua<Guid>>> save)
    {
        if (Request.HasFormContentType && !Request.Form.Keys.Any(key => key.StartsWith("LichRanh[")))
            vm.LichRanh = [];
        if (ModelState.IsValid)
        {
            var result = await save();
            if (result.ThanhCong)
            {
                Success(vm.MaNhuCau.HasValue ? "Cập nhật nhu cầu thành công" : vm.BanNhap ? "Đã lưu nháp" : "Tạo nhu cầu thành công");
                return RedirectToAction(nameof(Index), new
                {
                    state = vm.BanNhap ? "BanNhap" : "DangMo"
                });
            }
            ModelState.AddModelError(result.Truong ?? "", result.ThongBao!);
        }
        var model = vm.ToInput();
        if (model.Id is Guid id)
            ViewBag.ModerationInfo = (await service.KiemDuyetAsync()).GetValueOrDefault(id);
        await MonChoBieuMauAsync(model);
        return View(model.Id == null ? "Tao" : "Sua", model);
    }

    [HttpPost]
    public async Task<IActionResult> DeNghiXemLai(Guid id, string rowVersion)
    {
        ValidateInput();
        var sent = await service.DeNghiXemLaiAsync(id, rowVersion);
        Success(sent ? "Đã gửi đề nghị để quản trị xem lại nhu cầu." : "Đề nghị đã được gửi. Quản trị sẽ xem lại nhu cầu của bạn.");
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public async Task<IActionResult> Luu(NhuCauInput m)
    {
        if (Request.HasFormContentType && !Request.Form.Keys.Any(key => key.StartsWith("LichRanh[")))
            m.LichRanh = [];
        if (ModelState.IsValid)
            try
            {
                await service.LuuAsync(m);
                Success();
                return RedirectToAction(nameof(Index));
            }
            catch (LoiNghiepVu ex) { ModelState.AddModelError("", ex.Message); }
        if (m.Id is Guid id)
            ViewBag.ModerationInfo = (await service.KiemDuyetAsync()).GetValueOrDefault(id);
        await MonChoBieuMauAsync(m);
        return View(m.Id == null ? "Tao" : "Sua", m);
    }
    [HttpPost]
    public async Task<IActionResult> XacNhanConNhuCau(Guid id, string rowVersion)
    {
        await service.XacNhanConNhuCauAsync(id, rowVersion);
        Success("Đã xác nhận bạn còn tìm gia sư.");
        return RedirectToAction(nameof(Index));
    }

    [HttpPost]
    public async Task<IActionResult> TrangThai(Guid id, string state, string rowVersion)
    {
        await service.TrangThaiAsync(id, state, rowVersion);
        Success();
        return RedirectToAction(nameof(Index));
    }
}
