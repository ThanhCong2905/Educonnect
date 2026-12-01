namespace EduConnect.Mvc.Areas.NhuCau.ViewModels;

public sealed class NhuCauKiemDuyetViewModel
{
    public bool DangAn
    {
        get; set;
    }
    public string LyDo { get; set; } = "";
    public DateTimeOffset ThoiDiem
    {
        get; set;
    }
}
