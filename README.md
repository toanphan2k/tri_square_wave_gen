# Mạch tạo sóng vuông – tam giác

Bài tập lớn môn **Phân tích và Thiết kế mạch điện tử (EE5209)**, Trường Đại học Bách khoa – ĐHQG-HCM.
Nhóm **CH01_09**, GVHD: TS. Nguyễn Thanh Tuấn.

| Thành viên | MSSV |
|---|---|
| Phan Minh Toàn | 2670183 |
| Hoàng Sỹ Nhất | 2670173 |
| Đoàn Đình Nam | 2670171 |
| Nguyễn Nhựt Khanh | 2670168 |

## Nội dung

- **Mạch gián tiếp**: đa hài tự kích (LM741) nối tiếp tích phân RC, nguồn ±15 V, f ≈ 455 Hz.
- **Mạch trực tiếp**: Schmitt Trigger khép vòng với tích phân, nguồn ±12 V, f = 500 Hz.
- **Mô phỏng** Cadence PSpice với mô hình LM741, khảo sát thay đổi R, C.
- **Mạch thực tế**: NE555 + MCP602 nguồn đơn 5 V (≈ 660 Hz), lắp breadboard, hàn board và đo bằng DSO138.
- **Ứng dụng và kết luận**.

## Bài nộp

Thư mục [`submission/`](submission/):

- `Nhom CH01_09.pdf`: báo cáo.
- `Nhom CH01_09.pptx`: slide thuyết trình (script nằm trong speaker notes).

## Cấu trúc repo

```
tri_square_wave_gen/
├── README.md
├── submission/                    # Bài nộp: báo cáo PDF + slide
├── report/                        # Mã nguồn LaTeX của báo cáo
│   ├── main.tex                   # File gốc
│   ├── latexmkrc                  # Cấu hình build (pdflatex + bibtex)
│   ├── src/
│   │   ├── titlepage.tex
│   │   ├── chapter1_tong_quan.tex          # Tổng quan, cơ sở lý thuyết
│   │   ├── chapter2_mach_gian_tiep.tex     # Mạch gián tiếp
│   │   ├── chapter3_mach_truc_tiep.tex     # Mạch trực tiếp
│   │   ├── chapter4_mo_phong_so_sanh.tex   # Mô phỏng PSpice, so sánh
│   │   ├── chapter5_mach_thuc_te.tex       # Mạch thực tế NE555 + MCP602
│   │   ├── chapter6_ung_dung_thuc_te.tex   # Ứng dụng, kết luận
│   │   └── bibliography.tex
│   ├── ref/refs.bib               # Tài liệu tham khảo
│   ├── image/                     # Sơ đồ, kết quả mô phỏng
│   │   ├── real/                  # Ảnh mạch thật, ảnh đo DSO138
│   │   └── logo/
│   └── pspice/                    # Netlist và project OrCAD dùng cho báo cáo
├── schematics/                    # Project OrCAD Capture (gián tiếp, trực tiếp)
├── indirect_square_triangle.cir   # Netlist PSpice mạch gián tiếp
├── direct_square_triangle.cir     # Netlist PSpice mạch trực tiếp
├── generate_schematics.tcl        # Script tạo sơ đồ OrCAD
├── CALCULATIONS.md                # Ghi chú tính toán chi tiết
└── REQUIREMENTS.MD                # Yêu cầu định dạng báo cáo
```

## Build báo cáo

Cần TeX Live hoặc MiKTeX có `latexmk`:

```bash
cd report
latexmk main.tex
```

`latexmk` tự chạy pdflatex, bibtex và chạy lại đến khi các tham chiếu (hình, bảng, trích dẫn, số trang) ra đúng số. Nếu chỉ chạy `pdflatex` một lần, các tham chiếu sẽ hiện `??`.
