using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace NguyenThiThuyLinh_231230824.Entities;

public partial class HangHoa
{
    public int MaHang { get; set; }

    public int MaLoai { get; set; }

    public string TenHang { get; set; } = null!;

    [Range(100, 5000, ErrorMessage = "Gia phải từ 100-5000")]
    public decimal? Gia { get; set; }

    [RegularExpression(@"^.*\.(jpg|png|gif|tiff)$",
       ErrorMessage = "File phải có đuôi .jpg, .png, .gif hoặc .tiff")]
    public string? Anh { get; set; }

    public virtual LoaiHang? MaLoaiNavigation { get; set; } = null!;
}
