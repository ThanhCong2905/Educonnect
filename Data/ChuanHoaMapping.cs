using EduConnect.Mvc.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace EduConnect.Mvc.Data;

internal static class ChuanHoaMapping
{
    public static void Configure(ModelBuilder builder)
    {
        builder.Entity<HoSoGiaSuPhamVi>(entity =>
        {
            entity.ToTable("HoSoGiaSuPhamVi");
            entity.HasKey(x => new { x.HoSoGiaSuId, x.MonHocId, x.KhoiLop, x.PhanKienThuc });
            entity.HasOne<HoSoGiaSuMonDay>().WithMany()
                .HasForeignKey(x => new { x.HoSoGiaSuId, x.MonHocId }).OnDelete(DeleteBehavior.Cascade);
        });
        builder.Entity<HoSoGiaSuMonDay>(entity =>
        {
            entity.ToView("vw_HoSoGiaSuMonDay");
            ChiDoc(entity.Property(x => x.PhamViDay));
            ChiDoc(entity.Property(x => x.MatNaKhoi));
            ChiDoc(entity.Property(x => x.PhanKhoaHoc));
        });
        builder.Entity<BaiTapGiao>(entity =>
        {
            entity.ToView("vw_BaiTapGiao");
            entity.Property(x => x.BuoiHocId).IsRequired();
            ChiDoc(entity.Property(x => x.LopHocId));
        });
    }

    private static void ChiDoc<T>(PropertyBuilder<T> property)
    {
        property.ValueGeneratedNever();
        property.Metadata.SetBeforeSaveBehavior(PropertySaveBehavior.Ignore);
        property.Metadata.SetAfterSaveBehavior(PropertySaveBehavior.Ignore);
    }
}
