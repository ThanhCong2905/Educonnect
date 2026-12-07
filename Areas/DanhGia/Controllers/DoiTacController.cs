using EduConnect.Mvc.Areas.DanhGia.Services;
using EduConnect.Mvc.Areas.DanhGia.ViewModels;
using EduConnect.Mvc.Controllers;
using EduConnect.Mvc.Infrastructure;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;

namespace EduConnect.Mvc.Areas.DanhGia.Controllers;

[Area("DanhGia")]
public sealed class DoiTacController(DanhGiaDoiTacService service) : BaseController
{
    public async Task<IActionResult> Xem(Guid id)
    {
        return RedirectToAction(nameof(ChiTiet), new
        {
            id = await service.NguoiNhanAsync(id)
        });
    }
    [AllowAnonymous, HttpGet]
    public async Task<IActionResult> ChiTiet(Guid id, int trang = 1) => View(await service.LayAsync(id, trang));

    [Authorize(Roles = "HocSinh,PhuHuynh"), HttpGet]
    public async Task<IActionResult> Gui(Guid maLop) => View(await service.LayDeDanhGiaAsync(maLop));

    [Authorize(Roles = "HocSinh,PhuHuynh"), HttpPost]
    public async Task<IActionResult> Gui(DanhGiaDoiTacViewModel model)
    {
        if (ModelState.IsValid)
        {
            try
            {
                var person = await service.GuiAsync(model);
                Success("Đã lưu đánh giá.");
                return RedirectToAction(nameof(ChiTiet), new
                {
                    id = person
                });
            }
            catch (LoiNghiepVu ex) { ModelState.AddModelError(ex.Truong ?? "", ex.Message); }
        }
        return View(model);
    }

    [Authorize(Roles = "HocSinh,PhuHuynh"), HttpGet]
    public async Task<IActionResult> CuaToi(int trang = 1) => View("ChiTiet", await service.DaGuiAsync(trang));

    [Authorize(Roles = "HocSinh,PhuHuynh"), HttpGet]
    public async Task<IActionResult> Sua(Guid id) => View("Gui", await service.LayDeSuaAsync(id));

    [Authorize(Roles = "HocSinh,PhuHuynh"), HttpPost]
    public async Task<IActionResult> Sua(DanhGiaDoiTacViewModel model)
    {
        if (ModelState.IsValid)
            try
            {
                await service.CapNhatAsync(model);
                Success("Đã cập nhật đánh giá.");
                return RedirectToAction(nameof(CuaToi));
            }
            catch (LoiNghiepVu error) { ModelState.AddModelError(error.Truong ?? "", error.Message); }
        return View("Gui", model);
    }

    [Authorize(Roles = "GiaSu"), HttpPost]
    public async Task<IActionResult> PhanHoi(PhanHoiDoiTacViewModel model)
    {
        ValidateInput();
        var person = await service.PhanHoiAsync(model);
        Success("Đã lưu phản hồi.");
        return RedirectToAction(nameof(ChiTiet), new
        {
            id = person
        });
    }

    public async Task<IActionResult> LichSu(Guid id) => View(await service.LichSuAsync(id));
}
