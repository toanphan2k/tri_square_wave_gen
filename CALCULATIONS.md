# Phân Tích & Tính Toán Chi Tiết Mạch Tạo Sóng Vuông / Tam Giác (Gián Tiếp & Trực Tiếp)

Tài liệu này trình bày toàn bộ cơ sở lý thuyết, phân loại cấu trúc, chứng minh công thức từng bước bằng **Định luật Kirchhoff về dòng điện (KCL)**, **Định luật Kirchhoff về điện áp (KVL)**, **Lý thuyết Khuếch đại thuật toán (Op-Amp) lý tưởng**, cũng như phân tích ảnh hưởng của việc thay đổi từng thông số **điện trở ($R$), tụ điện ($C$), nguồn cấp ($\pm V_{CC}$) và điện áp đầu vào/điều khiển ($V_{in}$)** đối với cả hai mạch tạo sóng vuông/tam giác **gián tiếp** và **trực tiếp**.

---

## Mục Lục

1. [Cơ Sở Lý Thuyết: Sóng Vuông, Sóng Tam Giác, Op-Amp Lý Tưởng & Mạch Tích Phân RC](#1-cơ-sở-lý-thuyết-sóng-vuông-sóng-tam-giác-op-amp-lý-tưởng--mạch-tích-phân-rc)
2. [Phân Loại Mạch Tạo Sóng Vuông / Tam Giác: Gián Tiếp và Trực Tiếp](#2-phân-loại-mạch-tạo-sóng-vuông--tam-giác-gián-tiếp-và-trực-tiếp)
3. [Mạch 1: Mạch Tạo Sóng Vuông / Tam Giác GIÁN TIẾP (Theo sơ đồ `ref.png`)](#3-mạch-1-mạch-tạo-sóng-vuông--tam-giác-gián-tiếp-theo-sơ-đồ-refpng)
   - [3.1. Cấu trúc mạch & Vai trò linh kiện](#31-cấu-trúc-mạch--vai-trò-linh-kiện)
   - [3.2. Tính toán từng bước Tầng 1 — Sóng vuông ngõ ra $V_{out,sq}(t)$](#32-tính-toán-từng-bước-tầng-1--sóng-vuông-ngõ-ra-v_outsqt)
   - [3.3. Tính toán từng bước Tầng 2 — Sóng tam giác ngõ ra $V_{out,tri}(t)$](#33-tính-toán-từng-bước-tầng-2--sóng-tam-giác-ngõ-ra-v_outtrit)
   - [3.4. Thay số cụ thể theo Netlist `indirect_square_triangle.cir`](#34-thay-số-cụ-thể-theo-netlist-indirect_square_trianglecir)
   - [3.5. Ảnh hưởng khi thay đổi $R$, $C$, $\pm V_{CC}$ và $V_{in}$ trong mạch Gián tiếp](#35-ảnh-hưởng-khi-thay-đổi-r-c-pm-v_cc-và-v_in-trong-mạch-gián-tiếp)
4. [Mạch 2: Mạch Tạo Sóng Vuông / Tam Giác TRỰC TIẾP (Vòng Kín)](#4-mạch-2-mạch-tạo-sóng-vuông--tam-giác-trực-tiếp-vòng-kín)
   - [4.1. Cấu trúc mạch & Nguyên lý hoạt động](#41-cấu-trúc-mạch--nguyên-lý-hoạt-động)
   - [4.2. Tính toán từng bước Khối 1 (Schmitt Trigger) — Ngưỡng lật & $V_{out,sq}(t)$](#42-tính-toán-từng-bước-khối-1-schmitt-trigger--ngưỡng-lật--v_outsqt)
   - [4.3. Tính toán từng bước Khối 2 (Tích phân) & Ghép vòng kín — $V_{out,tri}(t)$, $T$, $f$](#43-tính-toán-từng-bước-khối-2-tích-phân--ghép-vòng-kín--v_outtrit-t-f)
   - [4.4. Thay số cụ thể theo Netlist `direct_square_triangle.cir`](#44-thay-số-cụ-thể-theo-netlist-direct_square_trianglecir)
   - [4.5. Ảnh hưởng khi thay đổi $R$, $C$, $\pm V_{CC}$ và $V_{in}$ trong mạch Trực tiếp](#45-ảnh-hưởng-khi-thay-đổi-r-c-pm-v_cc-và-v_in-trong-mạch-trực-tiếp)
5. [So Sánh Tổng Hợp Hai Mạch & Lưu Ý Thực Tế Trên Cadence PSpice](#5-so-sánh-tổng-hợp-hai-mạch--lưu-ý-thực-tế-trên-cadence-pspice)

---

## 1. Cơ Sở Lý Thuyết: Sóng Vuông, Sóng Tam Giác, Op-Amp Lý Tưởng & Mạch Tích Phân RC

### 1.1. Khái niệm sóng vuông và sóng tam giác

1. **Sóng vuông (Square Wave):**
   Là tín hiệu tuần hoàn chu kỳ $T$ (tần số $f = \frac{1}{T}$), trong đó điện áp chuyển mạch tức thời giữa hai mức hằng số đối xứng $+V_m$ và $-V_m$:
   $$v_{sq}(t) = \begin{cases} +V_m, & 0 \le t < T_1 \\ -V_m, & T_1 \le t < T_1 + T_2 = T \end{cases}$$
   - Biên độ đỉnh-đỉnh: $V_{sq,pp} = 2V_m$.
   - Hệ số lấp đầy (Duty Cycle): $D = \frac{T_1}{T} \times 100\%$. Với **sóng vuông đối xứng**, $T_1 = T_2 = \frac{T}{2} \implies D = 50\%$.

2. **Sóng tam giác (Triangle Wave):**
   Là tín hiệu tuần hoàn chu kỳ $T$, trong đó điện áp biến thiên **tuyến tính theo thời gian** (đường thẳng sườn lên từ $0$ đến $T_1$ và đường thẳng sườn xuống từ $T_1$ đến $T$) giữa đỉnh dưới $-V_{\Delta}$ và đỉnh trên $+V_{\Delta}$:
   $$v_{tri}(t) = \begin{cases} -V_{\Delta} + \dfrac{2V_{\Delta}}{T_1} t, & 0 \le t < T_1 \\[10pt] +V_{\Delta} - \dfrac{2V_{\Delta}}{T_2} (t - T_1), & T_1 \le t < T \end{cases}$$
   - Khi $T_1 = T_2 = \frac{T}{2}$, ta có sóng tam giác cân (đối xứng). Khi $T_1 \ne T_2$, sóng trở thành tam giác lệch hoặc **sóng răng cưa (Sawtooth Wave)**.
   - **Quan hệ toán học cốt lõi:** Đạo hàm của hàm bậc nhất là hằng số; ngược lại, **tích phân theo thời gian của sóng vuông (hằng số từng đoạn) chính là sóng tam giác (tuyến tính từng đoạn)**.

---

### 1.2. Lý thuyết Khuếch đại thuật toán (Op-Amp) lý tưởng

Một Op-Amp lý tưởng được cấp nguồn đối xứng $\pm V_{CC}$ có các đặc tính:
- Hệ số khuếch đại vòng hở vi sai: $A_{OL} \to \infty$.
- Điện trở vào vi sai: $R_{in} \to \infty \implies$ **Dòng điện đi vào hai chân tín hiệu luôn bằng 0**:
  $$I^+ = 0, \qquad I^- = 0$$
- Điện trở ra: $R_{out} = 0$ (áp ra không phụ thuộc dòng tải).
- Dải thông $BW \to \infty$, tốc độ tăng áp (Slew Rate) $SR \to \infty$, điện áp lệch không $V_{OS} = 0$.

Từ đó, Op-Amp làm việc ở **hai chế độ cơ bản**:

1. **Chế độ khuếch đại tuyến tính (có hồi tiếp âm ổn định, ví dụ Mạch tích phân):**
   Do $V_{out} = A_{OL}(V^+ - V^-)$ hữu hạn khi $A_{OL} \to \infty$, hiệu điện thế giữa hai ngõ vào tiến về 0 (**nguyên lý ngắn mạch ảo — Virtual Short**):
   $$V^+ = V^-$$
   Đặc biệt, nếu chân không đảo nối đất ($V^+ = 0$), thì $V^- = 0$ (**đất ảo — Virtual Ground**).

2. **Chế độ so sánh / phi tuyến bão hòa (vòng hở hoặc có hồi tiếp dương, ví dụ Mạch đa hài, Schmitt Trigger):**
   Chỉ cần một chênh lệch rất nhỏ giữa $V^+$ và $V^-$, ngõ ra lập tức bão hòa ở một trong hai mức nguồn:
   $$V_{out} = \begin{cases} +V_{sat}, & V^+ > V^- \\ -V_{sat}, & V^+ < V^- \end{cases}$$
   *(Với Op-Amp lý tưởng thuần túy $V_{sat} = V_{CC}$; với Op-Amp thực tế như `uA741` cấp nguồn $\pm 15\;\text{V}$, sụt áp nội tầng ra làm $V_{sat} \approx \pm 14.45\;\text{V}$).*

---

### 1.3. Mạch tích phân RC dùng Op-Amp (Khảo sát cơ bản với nguồn đầu vào $V_{in}$)

Xét mạch tích phân đảo RC cơ bản: điện trở $R$ nối từ nguồn $V_{in}(t)$ vào chân đảo (`-`), tụ điện $C$ nối hồi tiếp âm từ ngõ ra $V_{out}(t)$ về chân đảo (`-`), chân không đảo (`+`) nối đất ($0\;\text{V}$).

- **Bước 1 (Áp dụng Op-Amp lý tưởng):**
  Do mạch có hồi tiếp âm qua tụ $C$ và $V^+ = 0\;\text{V}$, ta có đất ảo tại chân đảo:
  $$I^- = 0, \qquad V^- = V^+ = 0\;\text{V}$$

- **Bước 2 (Áp dụng KVL trên nhánh vào và nhánh hồi tiếp):**
  - Điện áp rơi trên điện trở $R$ (chiều từ $V_{in}$ tới nút $V^-$):
    $$u_R(t) = V_{in}(t) - V^- = V_{in}(t) \implies i_R(t) = \frac{V_{in}(t)}{R}$$
  - Điện áp trên tụ $C$ (chọn cực dương tại nút $V^-$, cực âm tại $V_{out}$):
    $$u_C(t) = V^- - V_{out}(t) = -V_{out}(t) \implies i_C(t) = C \frac{du_C(t)}{dt} = -C \frac{dV_{out}(t)}{dt}$$

- **Bước 3 (Áp dụng KCL tại nút đảo $V^-$):**
  Tổng dòng đi vào nút $V^-$ bằng tổng dòng đi ra khỏi nút $V^-$:
  $$i_R(t) = i_C(t) + I^-$$
  Thay $I^- = 0$, $i_R(t)$ và $i_C(t)$ vào:
  $$\frac{V_{in}(t)}{R} = -C \frac{dV_{out}(t)}{dt} \implies \frac{dV_{out}(t)}{dt} = -\frac{1}{RC} V_{in}(t)$$
  Lấy tích phân hai vế từ $t_0$ đến $t$:
  $$V_{out}(t) = V_{out}(t_0) - \frac{1}{RC} \int_{t_0}^{t} V_{in}(\tau)\,d\tau$$

- **Ý nghĩa khi $V_{in}(t)$ là sóng vuông đối xứng biên độ $\pm V_{in}$, chu kỳ $T$:**
  - Khi $V_{in}(t) = +V_{in} > 0$: đạo hàm $\dfrac{dV_{out}}{dt} = -\dfrac{V_{in}}{RC} < 0$ là hằng số âm $\implies V_{out}(t)$ là **đường thẳng dốc xuống**.
  - Khi $V_{in}(t) = -V_{in} < 0$: đạo hàm $\dfrac{dV_{out}}{dt} = +\dfrac{V_{in}}{RC} > 0$ là hằng số dương $\implies V_{out}(t)$ là **đường thẳng dốc lên**.
  - Lượng biến thiên đỉnh-đỉnh sau một nửa chu kỳ $\Delta t = \frac{T}{2} = \frac{1}{2f}$:
    $$V_{out,pp} = \left|\Delta V_{out}\right| = \frac{V_{in}}{RC} \cdot \frac{T}{2} = \frac{V_{in}}{2 f R C}$$
  - **Nhận xét quan trọng:** Nếu $V_{in}(t)$ có dù chỉ một thành phần lệch một chiều rất nhỏ $V_{OS} \ne 0$, tích phân $\int V_{OS}\,dt = V_{OS} \cdot t$ sẽ tăng vô hạn theo thời gian khiến Op-Amp trôi dần tới bão hòa ($\pm V_{sat}$). Vì vậy, trong các mạch tích phân **vòng hở** thực tế (như Tầng 2 của `ref.png`), người ta luôn mắc thêm một điện trở lớn $R_5$ song song với tụ $C_2$ (thường chọn $R_5 \ge 10 R_4$) để khống chế độ lợi DC bằng $-R_5/R_4$.

---

## 2. Phân Loại Mạch Tạo Sóng Vuông / Tam Giác: Gián Tiếp và Trực Tiếp

Trong kỹ thuật mạch điện tử tương tự dùng Op-Amp, các mạch phát đồng thời hai dạng sóng vuông và tam giác được chia thành **hai nhóm cấu trúc**:

```mermaid
flowchart TD
    subgraph INDIRECT["1. Phương Pháp GIÁN TIẾP (Vòng hở 2 tầng nối tiếp - ref.png)"]
        direction LR
        A1["Tầng 1: Dao động đa hài tự kích<br/>(IC1 + R1, C1, R2, R3)"] -->|"Vout_sq (tự dao động độc lập)"| A2["Tầng 2: Mạch tích phân RC<br/>(IC2 + R4, C2, R5, R6)"]
        A2 -->|"Biến đổi gián tiếp"| A3["Vout_tri"]
    end

    subgraph DIRECT["2. Phương Pháp TRỰC TIẾP (Vòng kín hồi tiếp toàn cục)"]
        direction LR
        B1["Khối 1: Schmitt Trigger không đảo<br/>(IC1 + R1, R2)"] -->|"Vout_sq (±Vsat)"| B2["Khối 2: Mạch tích phân đảo RC<br/>(IC2 + R3, C1)"]
        B2 -->|"Vout_tri hồi tiếp trực tiếp"| B1
    end
```

1. **Mạch tạo sóng vuông / tam giác GIÁN TIẾP (Indirect Generator — đúng sơ đồ `ref.png`):**
   - **Nguyên lý:** Không tạo sóng tam giác trực tiếp ngay trong vòng dao động. Tầng 1 là một mạch dao động đa hài tự kích dùng Op-Amp (nạp/xả tụ $C_1$ theo quy luật **hàm mũ**) tự tạo ra **sóng vuông** $V_{out,sq}$ độc lập. Sau đó, sóng vuông này mới được đưa sang Tầng 2 (mạch tích phân RC có trở thoát DC $R_5$) để **tích phân gián tiếp** thành **sóng tam giác** $V_{out,tri}$. Tầng 2 không có đường hồi tiếp quay lại Tầng 1.
   - **Đặc điểm:** Hai tầng tách biệt dễ phân tích, nhưng biên độ sóng tam giác phụ thuộc ngược vào tần số của Tầng 1 ($V_{tri,pp} \propto \frac{1}{f}$) và cần điện trở $R_5$ song song $C_2$ để chống bão hòa DC (gây cong nhẹ sườn tam giác).

2. **Mạch tạo sóng vuông / tam giác TRỰC TIẾP (Direct Generator — Vòng kín Schmitt Trigger + Integrator):**
   - **Nguyên lý:** Ghép trực tiếp một **Mạch so sánh trễ (Schmitt Trigger)** và một **Mạch tích phân RC lý tưởng** thành **một vòng hồi tiếp kín duy nhất** chỉ dùng **1 tụ điện định thời duy nhất**. Tụ điện được nạp/xả bằng dòng hằng $I_C = \pm V_{sat}/R_3$, hình thành **trực tiếp đường dốc tuyến tính của sóng tam giác** làm tín hiệu định thời kích lật Schmitt Trigger tại hai ngưỡng $\pm V_{th}$.
   - **Đặc điểm:** Tự ổn định điểm làm việc DC mà **không cần điện trở rò song song tụ** $\implies$ độ tuyến tính sườn tam giác rất cao; đồng thời khi chỉnh tần số bằng $R_3$ hoặc $C_1$, **biên độ sóng tam giác giữ nguyên không đổi**!

---

## 3. Mạch 1: Mạch Tạo Sóng Vuông / Tam Giác GIÁN TIẾP (Theo sơ đồ `ref.png`)

### 3.1. Cấu trúc mạch & Vai trò linh kiện

Đối chiếu trực tiếp với hình tham khảo `ref.png` và file netlist `indirect_square_triangle.cir`:

- **Nguồn nuôi:** $+V_{CC}$ và $-V_{CC}$ cấp cho cả `IC1` và `IC2` (`uA741`). Gọi điện áp bão hòa ngõ ra của Op-Amp là $\pm V_{sat}$.
- **Tầng 1 (`IC1` - `uA741` — Mạch dao động đa hài phi ổn tạo sóng vuông $V_{out,sq}$):**
  - $R_2, R_3$: Cầu phân áp hồi tiếp dương từ ngõ ra `IC1` ($V_{out,sq}$) về chân không đảo `IC1 (+)` (nút `N_POS1`).
  - $R_1$ (biến trở tinh chỉnh tần số), $C_1$: Mạch nạp/xả RC ở nhánh hồi tiếp âm từ ngõ ra `IC1` ($V_{out,sq}$) về chân đảo `IC1 (-)` (nút `N_INV1`), tụ $C_1$ nối từ `IC1 (-)` xuống đất `0`.
- **Tầng 2 (`IC2` - `uA741` — Mạch tích phân RC thực tế tạo sóng tam giác $V_{out,tri}$):**
  - $R_4$: Điện trở đầu vào mạch tích phân, nối từ ngõ ra sóng vuông $V_{out,sq}$ tới chân đảo `IC2 (-)` (nút `N_INV2`).
  - $C_2$: Tụ tích phân mắc hồi tiếp âm từ ngõ ra `Vout` ($V_{out,tri}$) về chân đảo `IC2 (-)`.
  - $R_5$: Điện trở hồi tiếp DC lớn mắc song song với $C_2$ ($R_5 \gg X_{C2}$ tại tần số dao động, thường $R_5 \ge 10 R_4$) để ổn định điểm làm việc một chiều, chống trôi bão hòa ngõ ra `IC2`.
  - $R_6$: Điện trở nối từ chân không đảo `IC2 (+)` xuống đất `0`, chọn $R_6 = R_4 \parallel R_5$ để triệt tiêu sai số do dòng phân cực ngõ vào ($I_B$) của Op-Amp thực tế.

---

### 3.2. Tính toán từng bước Tầng 1 — Sóng vuông ngõ ra $V_{out,sq}(t)$

Để gọn ký hiệu, đặt $V_{sq}(t) \equiv V_{out,sq}(t)$ là điện áp sóng vuông ngõ ra Tầng 1, $V_1^+(t)$ là điện thế tại chân `IC1 (+)`, và $V_1^-(t) = V_{C1}(t)$ là điện thế tại chân `IC1 (-)` (cũng là điện áp trên tụ $C_1$).

#### Bước 1: Tìm điện áp ngưỡng tại chân không đảo $V_1^+$ bằng KCL và KVL

Do `IC1` có hồi tiếp dương nên hoạt động ở chế độ bão hòa: $V_{sq}(t)$ chỉ nhận một trong hai giá trị $+V_{sat}$ hoặc $-V_{sat}$.
Theo lý thuyết Op-Amp lý tưởng, dòng vào chân không đảo $I_1^+ = 0$.
*(Lưu ý: Tầng 2 nhìn từ $V_{sq}$ chỉ lấy dòng từ ngõ ra có $R_{out} = 0$ của `IC1`, nên hoàn toàn không làm thay đổi điện áp $V_{sq} = \pm V_{sat}$ của Tầng 1).*

Áp dụng **KCL** tại nút không đảo $V_1^+$ (`N_POS1`):
$$i_{R2} + i_{R3} + I_1^+ = 0$$
Áp dụng **KVL** (định luật Ohm theo điện thế nút với gốc đất $0\;\text{V}$):
$$\frac{V_1^+(t) - V_{sq}(t)}{R_2} + \frac{V_1^+(t) - 0}{R_3} + 0 = 0$$
Quy đồng và rút $V_1^+(t)$:
$$V_1^+(t)\left(\frac{1}{R_2} + \frac{1}{R_3}\right) = \frac{V_{sq}(t)}{R_2} \implies V_1^+(t) = \frac{R_3}{R_2 + R_3} V_{sq}(t)$$

Đặt **hệ số hồi tiếp dương** $\beta$:
$$\beta = \frac{R_3}{R_2 + R_3} \qquad (0 < \beta < 1)$$

Khi đó tồn tại hai mức ngưỡng lật trạng thái của `IC1`:
- **Ngưỡng lật trên (Upper Threshold):** Khi $V_{sq} = +V_{sat} \implies V_{UT} = +\beta V_{sat} = +\dfrac{R_3}{R_2 + R_3} V_{sat}$.
- **Ngưỡng lật dưới (Lower Threshold):** Khi $V_{sq} = -V_{sat} \implies V_{LT} = -\beta V_{sat} = -\dfrac{R_3}{R_2 + R_3} V_{sat}$.

---

#### Bước 2: Thiết lập phương trình vi phân nạp/xả tụ $C_1$ tại nút đảo $V_1^-$ bằng KCL và KVL

Theo lý thuyết Op-Amp lý tưởng: $I_1^- = 0$.
Áp dụng **KVL** cho nhánh tụ $C_1$ nối từ $V_1^-$ xuống đất: $V_1^-(t) = V_{C1}(t)$.
Áp dụng **KCL** tại nút đảo $V_1^-$ (`N_INV1`) — dòng từ $V_{sq}$ qua $R_1$ đi vào nút bằng tổng dòng nạp tụ $C_1$ và dòng vào $I_1^-$:
$$i_{R1}(t) = i_{C1}(t) + I_1^-$$
$$\frac{V_{sq}(t) - V_{C1}(t)}{R_1} = C_1 \frac{dV_{C1}(t)}{dt} + 0$$
$$\iff R_1 C_1 \frac{dV_{C1}(t)}{dt} + V_{C1}(t) = V_{sq}(t) \qquad (1)$$

---

#### Bước 3: Giải phương trình (1) trong hai nửa chu kỳ xác lập

1. **Nửa chu kỳ thứ nhất ($0 \le t < T_1$): Giả sử tại $t = 0^+$, `IC1` vừa lật lên trạng thái $V_{sq}(t) = +V_{sat}$**
   - Ngay tại thời điểm chuyển mạch $t = 0$, điện áp trên tụ $C_1$ liên tục và bằng ngưỡng dưới vừa chạm tới:
     $$V_{C1}(0^+) = V_{C1}(0^-) = V_{LT} = -\beta V_{sat}$$
   - Khi $t \to \infty$ (nếu không bị lật trạng thái), tụ $C_1$ sẽ nạp tiệm cận tới $V_{C1}(\infty) = +V_{sat}$.
   - Nghiệm tổng quát của phương trình vi phân bậc nhất (1) với hằng số thời gian $\tau_1 = R_1 C_1$:
     $$V_{C1}(t) = V_{C1}(\infty) + \left[V_{C1}(0^+) - V_{C1}(\infty)\right] e^{-\frac{t}{R_1 C_1}}$$
     $$V_{C1}(t) = +V_{sat} + \left(-\beta V_{sat} - V_{sat}\right) e^{-\frac{t}{R_1 C_1}} = V_{sat}\left[1 - (1 + \beta) e^{-\frac{t}{R_1 C_1}}\right]$$
   - Tụ $C_1$ nạp tăng dần cho đến thời điểm $t = T_1$ khi $V_{C1}(T_1)$ vừa chạm ngưỡng trên $V_{UT} = +\beta V_{sat}$ (ngay khi vượt $+\beta V_{sat}$, $V_1^- > V_1^+$ làm `IC1` lập tức lật xuống $-V_{sat}$):
     $$V_{C1}(T_1) = +\beta V_{sat} \iff V_{sat}\left[1 - (1 + \beta) e^{-\frac{T_1}{R_1 C_1}}\right] = \beta V_{sat}$$
     Chia hai vế cho $V_{sat} \ne 0$:
     $$1 - \beta = (1 + \beta) e^{-\frac{T_1}{R_1 C_1}} \implies e^{\frac{T_1}{R_1 C_1}} = \frac{1 + \beta}{1 - \beta}$$
     Lấy logarit tự nhiên hai vế:
     $$T_1 = R_1 C_1 \ln\left(\frac{1 + \beta}{1 - \beta}\right)$$
     Thay $\beta = \dfrac{R_3}{R_2 + R_3}$:
     $$\frac{1 + \beta}{1 - \beta} = \frac{1 + \dfrac{R_3}{R_2 + R_3}}{1 - \dfrac{R_3}{R_2 + R_3}} = \frac{R_2 + 2R_3}{R_2} = 1 + \frac{2R_3}{R_2}$$
     $$\implies T_1 = R_1 C_1 \ln\left(1 + \frac{2R_3}{R_2}\right)$$

2. **Nửa chu kỳ thứ hai ($T_1 \le t < T_1 + T_2$): `IC1` ở trạng thái $V_{sq}(t) = -V_{sat}$**
   - Đặt $t' = t - T_1$ ($0 \le t' < T_2$). Điều kiện đầu $V_{C1}(t'=0) = +\beta V_{sat}$, giá trị tiệm cận $V_{C1}(\infty) = -V_{sat}$:
     $$V_{C1}(t') = -V_{sat} + \left(\beta V_{sat} - (-V_{sat})\right) e^{-\frac{t'}{R_1 C_1}} = -V_{sat}\left[1 - (1 + \beta) e^{-\frac{t'}{R_1 C_1}}\right]$$
   - Tụ $C_1$ xả/nạp ngược tới thời điểm $t' = T_2$ khi chạm ngưỡng dưới $V_{LT} = -\beta V_{sat}$:
     $$-V_{sat}\left[1 - (1 + \beta) e^{-\frac{T_2}{R_1 C_1}}\right] = -\beta V_{sat} \implies T_2 = R_1 C_1 \ln\left(\frac{1 + \beta}{1 - \beta}\right) = R_1 C_1 \ln\left(1 + \frac{2R_3}{R_2}\right)$$

---

#### Bước 4: Tổng hợp kết quả cho sóng vuông $V_{out,sq}(t)$

- **Chu kỳ và tần số dao động:**
  $$T = T_1 + T_2 = 2 R_1 C_1 \ln\left(1 + \frac{2R_3}{R_2}\right)$$
  $$f = \frac{1}{T} = \frac{1}{2 R_1 C_1 \ln\left(1 + \dfrac{2R_3}{R_2}\right)}$$
  *(Trường hợp đặc biệt hay chọn trong thiết kế: nếu $R_2 = R_3 \implies \beta = 0.5 \implies \ln(3) \approx 1.0986 \implies T \approx 2.1972 R_1 C_1$; nếu chọn $2R_3 / R_2 = e - 1 \approx 1.718 \implies T = 2 R_1 C_1$).*
- **Hệ số lấp đầy:** $D = \dfrac{T_1}{T_1 + T_2} = 50\%$ (xung vuông đối xứng).
- **Biểu thức thời gian của sóng vuông $V_{out,sq}(t)$ (tuần hoàn với chu kỳ $T$):**
  $$V_{out,sq}(t) = \begin{cases} +V_{sat}, & kT \le t < kT + \dfrac{T}{2} \\[6pt] -V_{sat}, & kT + \dfrac{T}{2} \le t < (k+1)T \end{cases} \qquad (k \in \mathbb{Z})$$

---

### 3.3. Tính toán từng bước Tầng 2 — Sóng tam giác ngõ ra $V_{out,tri}(t)$

Đặt $V_{tri}(t) \equiv V_{out,tri}(t)$ là điện áp sóng tam giác tại ngõ ra Tầng 2 (`Vout` trên `ref.png`), ngõ vào Tầng 2 nhận trực tiếp sóng vuông $V_{sq}(t)$ từ Tầng 1.

#### Bước 1: Áp dụng Op-Amp lý tưởng tại các ngõ vào của `IC2`

- Chân không đảo `IC2 (+)` nối đất qua $R_6$. Vì dòng vào Op-Amp lý tưởng $I_2^+ = 0$, áp dụng **KVL** qua $R_6$:
  $$V_2^+ = 0 - I_2^+ R_6 = 0\;\text{V}$$
- Do `IC2` có hồi tiếp âm qua $C_2 \parallel R_5$ (khi chưa bão hòa), theo nguyên lý **ngắn mạch ảo** ta có đất ảo tại `IC2 (-)`:
  $$V_2^- = V_2^+ = 0\;\text{V}, \qquad I_2^- = 0$$

---

#### Bước 2: Trường hợp A — Phân tích theo Mạch tích phân lý tưởng ($R_5 \gg X_{C2}$, coi $i_{R5} \approx 0$)

Khi hằng số thời gian $\tau_{DC} = R_5 C_2 \gg \dfrac{T}{2}$ (tức $R_5 \gg \dfrac{T}{2C_2}$), dòng điện qua $R_5$ rất nhỏ so với dòng nạp tụ $C_2$.

Áp dụng **KCL** tại nút đảo $V_2^-$ (`N_INV2`):
$$i_{R4}(t) = i_{C2}(t) + I_2^-$$
Áp dụng **KVL** cho từng nhánh (với $V_2^- = 0\;\text{V}$):
- $i_{R4}(t) = \dfrac{V_{sq}(t) - V_2^-}{R_4} = \dfrac{V_{sq}(t)}{R_4}$
- $i_{C2}(t) = C_2 \dfrac{d\left(V_2^- - V_{tri}(t)\right)}{dt} = -C_2 \dfrac{dV_{tri}(t)}{dt}$

Thay vào phương trình KCL:
$$\frac{V_{sq}(t)}{R_4} = -C_2 \frac{dV_{tri}(t)}{dt} \implies \frac{dV_{tri}(t)}{dt} = -\frac{V_{sq}(t)}{R_4 C_2} \qquad (2)$$

Ở **trạng thái xác lập đối xứng** (nhờ $R_5$ giữ trị trung bình một chiều $\overline{V_{tri}} = 0\;\text{V}$), $V_{tri}(t)$ dao động đối xứng từ $+V_{tri,\max}$ xuống $-V_{tri,\max}$ rồi ngược lại:

1. **Trong nửa chu kỳ đầu ($0 \le t < \frac{T}{2}$, khi $V_{sq}(t) = +V_{sat}$):**
   Tích phân phương trình (2) từ $0$ đến $t$ với $V_{tri}(0) = +V_{tri,\max}$ thu được đường thẳng dốc xuống có hệ số góc $k_- = -\dfrac{V_{sat}}{R_4 C_2}$:
   $$V_{tri}(t) = +V_{tri,\max} - \frac{V_{sat}}{R_4 C_2} t$$
   Tại $t = \frac{T}{2}$, sóng tam giác đạt đỉnh âm $V_{tri}\left(\frac{T}{2}\right) = -V_{tri,\max}$:
   $$-V_{tri,\max} = +V_{tri,\max} - \frac{V_{sat}}{R_4 C_2} \cdot \frac{T}{2} \implies 2 V_{tri,\max} = \frac{V_{sat} \cdot T}{2 R_4 C_2}$$

2. **Thay chu kỳ $T = 2 R_1 C_1 \ln\left(1 + \dfrac{2R_3}{R_2}\right)$ từ Tầng 1 vào:**
   - **Biên độ đỉnh của sóng tam giác:**
     $$V_{tri,\max} = \frac{V_{sat}}{4 R_4 C_2} \cdot 2 R_1 C_1 \ln\left(1 + \frac{2R_3}{R_2}\right) = \frac{V_{sat}}{2} \cdot \frac{R_1 C_1}{R_4 C_2} \ln\left(1 + \frac{2R_3}{R_2}\right)$$
   - **Biên độ đỉnh-đỉnh của sóng tam giác:**
     $$V_{tri,pp} = 2 V_{tri,\max} = V_{sat} \cdot \frac{R_1 C_1}{R_4 C_2} \ln\left(1 + \frac{2R_3}{R_2}\right) = \frac{V_{sat}}{2 f R_4 C_2}$$

3. **Trong nửa chu kỳ sau ($\frac{T}{2} \le t < T$, khi $V_{sq}(t) = -V_{sat}$):**
   Ta thu được đường thẳng dốc lên với hệ số góc $k_+ = +\dfrac{V_{sat}}{R_4 C_2}$:
   $$V_{tri}(t) = -V_{tri,\max} + \frac{V_{sat}}{R_4 C_2}\left(t - \frac{T}{2}\right)$$

4. **Điều kiện không méo bão hòa ở Tầng 2:**
   Để đỉnh tam giác không bị xén ngang bởi nguồn cấp của `IC2`, ta bắt buộc phải thiết kế:
   $$V_{tri,\max} < V_{sat} \iff \frac{R_1 C_1}{R_4 C_2} \ln\left(1 + \frac{2R_3}{R_2}\right) < 2$$

---

#### Bước 3: Trường hợp B — Phương trình chính xác khi kể cả điện trở hồi tiếp $R_5$ hữu hạn

Nếu xét đầy đủ nhánh $R_5$ song song $C_2$ trong `ref.png`, áp dụng **KCL** chính xác tại nút đất ảo $V_2^- = 0$:
$$i_{R4}(t) + i_{R5}(t) + i_{C2}(t) = 0$$
*(chọn chiều cả 3 dòng cùng đi ra khỏi nút $V_2^-$)*:
$$\frac{0 - V_{sq}(t)}{R_4} + \frac{0 - V_{tri}(t)}{R_5} + C_2 \frac{d\left(0 - V_{tri}(t)\right)}{dt} = 0$$
$$\iff R_5 C_2 \frac{dV_{tri}(t)}{dt} + V_{tri}(t) = -\frac{R_5}{R_4} V_{sq}(t) \qquad (3)$$

Giải phương trình (3) trong nửa chu kỳ $0 \le t < \frac{T}{2}$ ($V_{sq} = +V_{sat}$) với điều kiện biên tuần hoàn đối xứng $V_{tri}(0) = +V_{tri,\max}$ và $V_{tri}\left(\frac{T}{2}\right) = -V_{tri,\max}$:
$$V_{tri}(t) = -\frac{R_5}{R_4} V_{sat} + \left(V_{tri,\max} + \frac{R_5}{R_4} V_{sat}\right) e^{-\frac{t}{R_5 C_2}}$$
Thay $t = \frac{T}{2}$:
$$-V_{tri,\max} = -\frac{R_5}{R_4} V_{sat} + \left(V_{tri,\max} + \frac{R_5}{R_4} V_{sat}\right) e^{-\frac{T}{2 R_5 C_2}}$$
Rút gọn thu được biên độ đỉnh chính xác:
$$V_{tri,\max} = \frac{R_5}{R_4} V_{sat} \cdot \frac{1 - e^{-\frac{T}{2 R_5 C_2}}}{1 + e^{-\frac{T}{2 R_5 C_2}}} = \frac{R_5}{R_4} V_{sat} \tanh\left(\frac{T}{4 R_5 C_2}\right)$$

> **Kiểm chứng sự hội tụ:** Khi chọn $R_5 C_2 \gg \frac{T}{4}$, đại lượng $x = \frac{T}{4 R_5 C_2} \ll 1$, khai triển $\tanh(x) \approx x - \frac{x^3}{3}$ cho ta:
> $$V_{tri,\max} \approx \frac{R_5}{R_4} V_{sat} \cdot \frac{T}{4 R_5 C_2} = \frac{V_{sat} T}{4 R_4 C_2}$$
> Trùng khớp hoàn toàn với công thức tích phân lý tưởng ở Trường hợp A!

---

### 3.4. Thay số cụ thể theo Netlist `indirect_square_triangle.cir`

Các thông số linh kiện trong file netlist `indirect_square_triangle.cir`:
- Nguồn cấp: $\pm V_{CC} = \pm 15\;\text{V}$ (với Op-Amp lý tưởng $V_{sat} = 15\;\text{V}$; với `uA741` thực tế $V_{sat} \approx 14.45\;\text{V}$).
- Tầng 1: $R_1 = 10\;\text{k}\Omega$, $C_1 = 0.1\;\mu\text{F}$, $R_2 = 10\;\text{k}\Omega$, $R_3 = 10\;\text{k}\Omega$.
- Tầng 2: $R_4 = 10\;\text{k}\Omega$, $C_2 = 0.1\;\mu\text{F}$, $R_5 = 100\;\text{k}\Omega$, $R_6 = 9.1\;\text{k}\Omega \approx R_4 \parallel R_5$.

Kết quả tính toán:
1. Hệ số hồi tiếp dương: $\beta = \dfrac{10\;\text{k}\Omega}{10\;\text{k}\Omega + 10\;\text{k}\Omega} = 0.5 \implies \ln\left(1 + \dfrac{2R_3}{R_2}\right) = \ln(3) \approx 1.0986$.
2. Chu kỳ và tần số:
   $$T = 2 \times 10^4 \times 10^{-7} \times \ln(3) \approx 2.197\;\text{ms} \implies f = \frac{1}{T} \approx 455.1\;\text{Hz}$$
3. Điện áp ngõ ra sóng vuông (`VOUT_SQUARE`):
   - Lý tưởng ($V_{sat} = 15\;\text{V}$): $\pm 15\;\text{V}$ ($30\;\text{V}_{pp}$).
   - Thực tế `uA741` ($V_{sat} \approx 14.45\;\text{V}$): $\pm 14.45\;\text{V}$ ($\approx 28.9\;\text{V}_{pp}$).
4. Điện áp ngõ ra sóng tam giác (`VOUT_TRIANGLE`):
   - Theo tích phân lý tưởng ($R_5 \to \infty$):
     $$V_{tri,\max} = \frac{V_{sat}}{2} \cdot \frac{1\;\text{ms}}{1\;\text{ms}} \cdot \ln(3) \approx 0.5493 \, V_{sat}$$
     - Với Op-Amp lý tưởng ($V_{sat} = 15\;\text{V}$): $V_{tri,\max} \approx \pm 8.24\;\text{V}$ ($16.48\;\text{V}_{pp}$).
     - Với `uA741` thực tế ($V_{sat} \approx 14.45\;\text{V}$): $V_{tri,\max} \approx \pm 7.94\;\text{V}$ ($15.88\;\text{V}_{pp}$).
   - Theo công thức chính xác có $R_5 = 100\;\text{k}\Omega$ ($\tau_{DC} = R_5 C_2 = 10\;\text{ms}$):
     $$V_{tri,\max} = 10 \, V_{sat} \tanh\left(\frac{2.197\;\text{ms}}{4 \times 10\;\text{ms}}\right) = 10 \, V_{sat} \tanh(0.05493) \approx 0.5488 \, V_{sat} \approx \pm 7.93\;\text{V}$$
     *(Sai khác biên độ do $R_5$ chỉ là $0.09\%$ — sườn tam giác rất thẳng và không hề bị bão hòa!).*

---

### 3.5. Ảnh hưởng khi thay đổi $R$, $C$, $\pm V_{CC}$ và $V_{in}$ trong mạch Gián tiếp

#### A. Khi thay đổi các điện trở và tụ điện ($R_1..R_6, C_1, C_2$)

| Linh kiện thay đổi (Giả sử **TĂNG** giá trị) | Ảnh hưởng tới sóng vuông $V_{out,sq}$ (Tầng 1) | Ảnh hưởng tới sóng tam giác $V_{out,tri}$ (Tầng 2) | Giải thích vật lý & Lưu ý giới hạn |
| :--- | :--- | :--- | :--- |
| **Tăng $R_1$** hoặc **Tăng $C_1$** | - Biên độ $\pm V_{sat}$ **không đổi**.<br/>- Chu kỳ $T$ **tăng** tuyến tính $\implies$ Tần số $f$ **giảm** tỉ lệ nghịch. | - Tần số $f$ **giảm** theo Tầng 1.<br/>- Độ dốc sườn $\pm \frac{V_{sat}}{R_4 C_2}$ không đổi, nhưng thời gian tích phân $T/2$ dài hơn nên **biên độ $V_{tri,\max}$ TĂNG tỉ lệ thuận** với $R_1 C_1$. | **Nhược điểm lớn nhất của mạch gián tiếp:** Tăng $R_1$ hoặc $C_1$ quá mức khiến $V_{tri,\max}$ vượt $V_{sat}$ $\implies$ đỉnh tam giác bị **cắt bằng thành hình thang**! |
| **Tăng $R_2$** | - Hệ số $\beta = \frac{R_3}{R_2+R_3}$ **giảm** $\implies$ ngưỡng lật $\pm \beta V_{sat}$ hẹp lại.<br/>- Chu kỳ $T$ **giảm** $\implies$ Tần số $f$ **tăng**.<br/>- Biên độ $\pm V_{sat}$ **không đổi**. | - Tần số $f$ **tăng**.<br/>- Thời gian tích phân $T/2$ ngắn lại nên **biên độ $V_{tri,\max}$ GIẢM** theo hàm $\ln\left(1 + \frac{2R_3}{R_2}\right)$. | Ngược lại, nếu giảm $R_2$ thì $\beta$ tăng, $T$ tăng, $f$ giảm và $V_{tri,\max}$ tăng. |
| **Tăng $R_3$** | - Hệ số $\beta$ **tăng** $\implies$ ngưỡng lật $\pm \beta V_{sat}$ mở rộng.<br/>- Chu kỳ $T$ **tăng** $\implies$ Tần số $f$ **giảm**.<br/>- Biên độ $\pm V_{sat}$ **không đổi**. | - Tần số $f$ **giảm**.<br/>- **Biên độ $V_{tri,\max}$ TĂNG** theo $\ln\left(1 + \frac{2R_3}{R_2}\right)$. | Nếu tăng quá lớn làm $V_{tri,\max} \ge V_{sat}$, ngõ ra Tầng 2 bị xén đỉnh. |
| **Tăng $R_4$** hoặc **Tăng $C_2$** | **Không ảnh hưởng** (do Tầng 2 không hồi tiếp về Tầng 1). | - Tần số $f$ **không đổi**.<br/>- Dòng nạp $C_2$ giảm (hoặc hằng số tích phân $R_4 C_2$ lớn lên) $\implies$ độ dốc sườn giảm $\implies$ **biên độ $V_{tri,\max}$ GIẢM tỉ lệ nghịch** với $R_4 C_2$. | Đây là cách chỉnh riêng biên độ sóng tam giác mà không làm đổi tần số dao động $f$. |
| **Tăng $R_5$** | **Không ảnh hưởng**. | - Sườn sóng tam giác **càng thẳng (tuyến tính hơn)** do $\tau_{DC} = R_5 C_2$ lớn.<br/>- Tuy nhiên nếu $R_5 \to \infty$ (bỏ $R_5$), điện áp lệch DC $V_{OS}$ tích lũy sẽ đẩy `IC2` trôi dần tới bão hòa $+V_{sat}$ hoặc $-V_{sat}$. | Ngược lại, nếu giảm $R_5$ quá nhỏ ($R_5 \sim R_4$), sườn tam giác bị uốn cong thành hàm mũ (giống mạch lọc thông thấp RC). Quy tắc chuẩn: $R_5 \approx (10 \div 20) R_4$. |
| **Thay đổi $R_6$** | **Không ảnh hưởng**. | Với Op-Amp lý tưởng ($I_B = 0$): không ảnh hưởng.<br/>Với Op-Amp thực tế: lệch khỏi $R_4 \parallel R_5$ làm xuất hiện một mức dịch DC nhỏ $V_{DC,offset} \approx I_B \left(R_5 - R_6 \frac{R_4+R_5}{R_4}\right)$ trên sóng tam giác. | Chọn tối ưu $R_6 = R_4 \parallel R_5$. |

#### B. Khi thay đổi nguồn cấp $\pm V_{CC}$ và điện áp đầu vào / tham chiếu $V_{in}$

1. **Thay đổi nguồn nuôi đối xứng $\pm V_{CC}$ (tức thay đổi $\pm V_{sat}$):**
   - Tần số $f$ của cả hai sóng **KHÔNG ĐỔI** (vì $V_{sat}$ triệt tiêu khỏi phương trình $\beta V_{sat} = V_{sat}[1 - (1+\beta)e^{-T_1/(R_1C_1)}]$).
   - Biên độ sóng vuông $\pm V_{sat}$ và biên độ sóng tam giác $V_{tri,\max} \propto V_{sat}$ **tăng/giảm tỉ lệ thuận** với $V_{CC}$.

2. **Thay đổi $V_{in}$ khi xét riêng Tầng 2 (đưa một nguồn sóng vuông ngoài $V_{in}(t)$ thay cho Tầng 1 vào đầu điện trở $R_4$):**
   - **Tăng biên độ $V_{in}$:** Độ dốc $\left|\frac{dV_{tri}}{dt}\right| = \frac{V_{in}}{R_4 C_2}$ tăng tỉ lệ thuận $\implies$ biên độ sóng tam giác $V_{tri,\max} = \frac{V_{in}}{4 f_{in} R_4 C_2}$ tăng tỉ lệ thuận (cho đến khi chạm $\pm V_{sat}$ thì bị xén đỉnh).
   - **Tăng tần số $f_{in}$ của $V_{in}(t)$:** Thời gian tích phân mỗi nửa chu kỳ giảm $\implies$ biên độ $V_{tri,\max}$ giảm tỉ lệ nghịch ($1/f_{in}$).
   - **Thêm thành phần một chiều $V_{DC}$ vào $V_{in}(t)$:** Sóng tam giác bị dịch mức trung bình một lượng $-\frac{R_5}{R_4} V_{DC}$ (dễ gây bão hòa một phía nếu $|V_{DC}|$ lớn).

3. **Thay đổi $V_{in}$ nếu đưa một điện áp điều khiển một chiều $V_{in}$ vào chân dưới của $R_3$ ở Tầng 1 (thay vì nối đất `0`, với $|V_{in}| < V_{sat}$):**
   - Áp dụng KCL tại `IC1 (+)`: $\dfrac{V_1^+ - V_{sq}}{R_2} + \dfrac{V_1^+ - V_{in}}{R_3} = 0 \implies V_1^+ = \beta V_{sq} + (1 - \beta) V_{in}$.
   - Hai ngưỡng lật bị dịch lệch nhau:
     $$V_{UT} = +\beta V_{sat} + (1 - \beta)V_{in}, \qquad V_{LT} = -\beta V_{sat} + (1 - \beta)V_{in}$$
   - Khi đó $T_1 \ne T_2$:
     $$T_1 = R_1 C_1 \ln\left(\frac{V_{sat} + \beta V_{sat} - (1-\beta)V_{in}}{V_{sat} - \beta V_{sat} - (1-\beta)V_{in}}\right), \qquad T_2 = R_1 C_1 \ln\left(\frac{V_{sat} + \beta V_{sat} + (1-\beta)V_{in}}{V_{sat} - \beta V_{sat} + (1-\beta)V_{in}}\right)$$
   - **Hệ quả:** Sóng vuông trở thành **xung chữ nhật bất đối xứng** ($D \ne 50\%$), đồng thời do $V_{sq}$ có trị trung bình DC khác 0 nên ngõ ra Tầng 2 bị dịch mức DC mạnh và biến dạng.

---

## 4. Mạch 2: Mạch Tạo Sóng Vuông / Tam Giác TRỰC TIẾP (Vòng Kín)

### 4.1. Cấu trúc mạch & Nguyên lý hoạt động

Đối chiếu trực tiếp với file netlist `direct_square_triangle.cir`:

```
                       R2 (20k)
              +--------/\/\/\--------+
              |                      |
              |      IC1 (uA741)     |          R3 (10k)               C1 (0.1u)
  V_tri       |      |\  +Vcc        |          /\/\/\          +-------||-------+
   o---/\/\/\-+------|+\   |         +----+-----/\/\/\----+     |                |
      R1 (10k)       |  \__|____o____|    |               |     |  IC2 (uA741)   |
                     |  /  |   Vout_sq    |               +-----|- \  +Vcc       |
                 +---|-/  -Vcc         (V_sq)                   |   \__|____o____+---> Vout_tri
                 |   |/                                   +-----| + /  |               (V_tri, hồi tiếp
                _|_                                       |     |  /  -Vcc              về đầu R1)
                GND                                    R4 (10k) |/
                                                          |
                                                         _|_
                                                         GND
```

- **Khối 1 (`IC1` - `uA741` — Mạch Schmitt Trigger không đảo):**
  - Chân đảo `IC1 (-)` nối đất ($0\;\text{V}$).
  - Điện trở $R_1$ nối từ ngõ ra sóng tam giác $V_{tri}$ tới chân không đảo `IC1 (+)` (nút `N_POS1`).
  - Điện trở $R_2$ nối hồi tiếp dương từ ngõ ra sóng vuông $V_{sq}$ về chân không đảo `IC1 (+)` (với điều kiện thiết kế $R_2 > R_1$).
- **Khối 2 (`IC2` - `uA741` — Mạch tích phân đảo RC trực tiếp):**
  - Điện trở $R_3$ nối từ $V_{sq}$ vào chân đảo `IC2 (-)` (nút `N_INV2`).
  - Tụ điện $C_1$ nối hồi tiếp âm từ ngõ ra $V_{tri}$ về chân đảo `IC2 (-)`. *(Không cần điện trở rò song song $C_1$ vì vòng kín tự giới hạn đỉnh trên/dưới của $V_{tri}$ mỗi nửa chu kỳ!).*
  - Điện trở $R_4 = R_3$ nối từ `IC2 (+)` xuống đất để bù dòng phân cực ngõ vào.

**Chu trình khép kín:**
Khi $V_{sq} = +V_{sat}$, dòng hằng $+V_{sat}/R_3$ đi vào tụ $C_1$ làm $V_{tri}$ giảm tuyến tính đều đặn. Khi $V_{tri}$ giảm chạm ngưỡng dưới $V_{LT} < 0$, nút `IC1 (+)` đổi dấu âm làm `IC1` lật tức thời sang $V_{sq} = -V_{sat}$. Dòng qua $R_3$ đổi chiều thành $-V_{sat}/R_3$, tụ $C_1$ nạp ngược chiều làm $V_{tri}$ tăng tuyến tính đều đặn cho tới khi chạm ngưỡng trên $V_{UT} > 0$, kích `IC1` lật lại $+V_{sat}$. Chu trình tự duy trì vô hạn.

---

### 4.2. Tính toán từng bước Khối 1 (Schmitt Trigger) — Ngưỡng lật & $V_{out,sq}(t)$

Ký hiệu $V_{sq}(t) \equiv V_{out,sq}(t)$ là sóng vuông ngõ ra và $V_{tri}(t) \equiv V_{out,tri}(t)$ là sóng tam giác ngõ ra.

#### Bước 1: Tính điện thế nút không đảo $V_1^+(t)$ bằng KCL và KVL

Theo lý thuyết Op-Amp lý tưởng:
$$I_1^+ = 0, \qquad I_1^- = 0, \qquad V_1^- = 0\;\text{V}$$
Áp dụng **KCL** tại nút không đảo $V_1^+$ (`N_POS1`):
$$i_{R1}(t) + i_{R2}(t) + I_1^+ = 0$$
Áp dụng **KVL** theo điện thế nút:
$$\frac{V_1^+(t) - V_{tri}(t)}{R_1} + \frac{V_1^+(t) - V_{sq}(t)}{R_2} + 0 = 0$$
Quy đồng mẫu số $R_1 R_2$:
$$R_2\left(V_1^+(t) - V_{tri}(t)\right) + R_1\left(V_1^+(t) - V_{sq}(t)\right) = 0$$
$$\implies V_1^+(t) = \frac{R_2 V_{tri}(t) + R_1 V_{sq}(t)}{R_1 + R_2} \qquad (4)$$

---

#### Bước 2: Tìm hai ngưỡng lật trạng thái $V_{UT}$ và $V_{LT}$

`IC1` chuyển trạng thái ngay tại thời điểm $V_1^+(t) = V_1^- = 0\;\text{V}$. Từ phương trình (4):
$$V_1^+(t) = 0 \iff R_2 V_{tri}(t) + R_1 V_{sq}(t) = 0 \iff V_{tri}(t) = -\frac{R_1}{R_2} V_{sq}(t)$$

Xét hai trạng thái bão hòa của $V_{sq}$:
1. **Khi đang ở $V_{sq} = +V_{sat}$:** Sóng tam giác $V_{tri}(t)$ đang đi xuống và sẽ kích `IC1` lật xuống $-V_{sat}$ ngay khi chạm **Ngưỡng lật dưới ($V_{LT}$)**:
   $$V_{LT} = -\frac{R_1}{R_2} V_{sat}$$
2. **Khi đang ở $V_{sq} = -V_{sat}$:** Sóng tam giác $V_{tri}(t)$ đang đi lên và sẽ kích `IC1` lật lên $+V_{sat}$ ngay khi chạm **Ngưỡng lật trên ($V_{UT}$)**:
   $$V_{UT} = -\frac{R_1}{R_2}(-V_{sat}) = +\frac{R_1}{R_2} V_{sat}$$

- **Độ rộng vùng trễ (Hysteresis Width) = Biên độ đỉnh-đỉnh của sóng tam giác:**
  $$\Delta V_H = V_{UT} - V_{LT} = \frac{2 R_1}{R_2} V_{sat}$$
- **Điều kiện bắt buộc để mạch dao động:**
  Ngưỡng lật $\left|V_{UT}\right|$ phải nhỏ hơn mức bão hòa đầu ra $V_{sat}$ của bộ tích phân `IC2` (nếu không, `IC2` sẽ chạm bão hòa trước khi đủ áp lật `IC1`, mạch sẽ bị khóa cứng một chiều):
  $$\frac{R_1}{R_2} V_{sat} < V_{sat} \iff R_2 > R_1$$

---

### 4.3. Tính toán từng bước Khối 2 (Tích phân) & Ghép vòng kín — $V_{out,tri}(t)$, $T$, $f$

#### Bước 1: Phương trình vi phân của Khối tích phân `IC2` bằng KCL và KVL

Theo lý thuyết Op-Amp lý tưởng cho `IC2` (có hồi tiếp âm qua $C_1$), ta có đất ảo tại `IC2 (-)`:
$$I_2^+ = 0 \implies V_2^+ = 0 - I_2^+ R_4 = 0\;\text{V}$$
$$V_2^- = V_2^+ = 0\;\text{V}, \qquad I_2^- = 0$$

Áp dụng **KCL** tại nút đảo $V_2^-$ (`N_INV2`):
$$i_{R3}(t) = i_{C1}(t) + I_2^-$$
Áp dụng **KVL**:
- $i_{R3}(t) = \dfrac{V_{sq}(t) - V_2^-}{R_3} = \dfrac{V_{sq}(t)}{R_3}$
- $i_{C1}(t) = C_1 \dfrac{d(V_2^- - V_{tri}(t))}{dt} = -C_1 \dfrac{dV_{tri}(t)}{dt}$

Suy ra:
$$\frac{V_{sq}(t)}{R_3} = -C_1 \frac{dV_{tri}(t)}{dt} \implies \frac{dV_{tri}(t)}{dt} = -\frac{V_{sq}(t)}{R_3 C_1} \qquad (5)$$

---

#### Bước 2: Giải vòng kín trên từng nửa chu kỳ để tìm $T_1, T_2, T, f$

1. **Nửa chu kỳ 1 ($0 \le t < T_1$): Tại $t = 0$, $V_{tri}$ vừa chạm $V_{UT} = +\frac{R_1}{R_2} V_{sat}$ làm `IC1` lật lên $V_{sq}(t) = +V_{sat}$**
   - Thay $V_{sq}(t) = +V_{sat}$ vào (5) và tích phân từ $0$ đến $t$ với điều kiện đầu $V_{tri}(0) = V_{UT} = +\frac{R_1}{R_2} V_{sat}$:
     $$V_{tri}(t) = +\frac{R_1}{R_2} V_{sat} - \frac{V_{sat}}{R_3 C_1} t \qquad (0 \le t < T_1)$$
   - Nửa chu kỳ 1 kết thúc tại $t = T_1$ khi $V_{tri}(T_1)$ giảm chạm đúng ngưỡng dưới $V_{LT} = -\frac{R_1}{R_2} V_{sat}$:
     $$-\frac{R_1}{R_2} V_{sat} = +\frac{R_1}{R_2} V_{sat} - \frac{V_{sat}}{R_3 C_1} T_1$$
   - Chia hai vế cho $V_{sat} \ne 0$:
     $$\frac{T_1}{R_3 C_1} = \frac{2 R_1}{R_2} \implies T_1 = \frac{2 R_1 R_3 C_1}{R_2}$$

2. **Nửa chu kỳ 2 ($T_1 \le t < T_1 + T_2$): Tại $t = T_1$, `IC1` lật xuống $V_{sq}(t) = -V_{sat}$**
   - Thay $V_{sq}(t) = -V_{sat}$ vào (5) và tích phân từ $T_1$ đến $t$ với $V_{tri}(T_1) = V_{LT} = -\frac{R_1}{R_2} V_{sat}$:
     $$V_{tri}(t) = -\frac{R_1}{R_2} V_{sat} + \frac{V_{sat}}{R_3 C_1}(t - T_1) \qquad (T_1 \le t < T_1 + T_2)$$
   - Nửa chu kỳ 2 kết thúc tại $t = T_1 + T_2$ khi $V_{tri}$ tăng chạm ngưỡng trên $V_{UT} = +\frac{R_1}{R_2} V_{sat}$:
     $$+\frac{R_1}{R_2} V_{sat} = -\frac{R_1}{R_2} V_{sat} + \frac{V_{sat}}{R_3 C_1} T_2 \implies T_2 = \frac{2 R_1 R_3 C_1}{R_2} = T_1$$

---

#### Bước 3: Tổng hợp toàn bộ công thức mô tả $V_{out,sq}$ và $V_{out,tri}$ của Mạch Trực Tiếp

- **Chu kỳ và tần số dao động:**
  $$T = T_1 + T_2 = \frac{4 R_1 R_3 C_1}{R_2}, \qquad f = \frac{1}{T} = \frac{R_2}{4 R_1 R_3 C_1}$$
- **Hệ số lấp đầy:** $D = \dfrac{T_1}{T} = 50\%$ (đối xứng tuyệt đối).
- **Biên độ đỉnh và đỉnh-đỉnh của sóng vuông:**
  $$V_{sq,peak} = \pm V_{sat}, \qquad V_{sq,pp} = 2 V_{sat}$$
- **Biên độ đỉnh và đỉnh-đỉnh của sóng tam giác (hoàn toàn ĐỘC LẬP với $R_3, C_1$ và tần số $f$!):**
  $$V_{tri,peak} = \pm \frac{R_1}{R_2} V_{sat}, \qquad V_{tri,pp} = \frac{2 R_1}{R_2} V_{sat}$$
- **Phương trình dạng sóng theo thời gian (với chu kỳ $T = \frac{4 R_1 R_3 C_1}{R_2}$, $k \in \mathbb{Z}$):**
  $$V_{out,sq}(t) = \begin{cases} +V_{sat}, & kT \le t < kT + \dfrac{T}{2} \\[6pt] -V_{sat}, & kT + \dfrac{T}{2} \le t < (k+1)T \end{cases}$$
  $$V_{out,tri}(t) = \begin{cases} +\dfrac{R_1}{R_2} V_{sat} - \dfrac{V_{sat}}{R_3 C_1}(t - kT), & kT \le t < kT + \dfrac{T}{2} \\[10pt] -\dfrac{R_1}{R_2} V_{sat} + \dfrac{V_{sat}}{R_3 C_1}\left(t - kT - \dfrac{T}{2}\right), & kT + \dfrac{T}{2} \le t < (k+1)T \end{cases}$$

---

### 4.4. Thay số cụ thể theo Netlist `direct_square_triangle.cir`

Các thông số trong file `direct_square_triangle.cir`:
- Nguồn cấp: $\pm V_{CC} = \pm 15\;\text{V}$ ($V_{sat} = 15\;\text{V}$ lý tưởng; $V_{sat} \approx 14.45\;\text{V}$ với `uA741`).
- Khối 1 (Schmitt Trigger): $R_1 = 10\;\text{k}\Omega$, $R_2 = 20\;\text{k}\Omega$ (thỏa mãn $R_2 > R_1$, tỉ số $R_1/R_2 = 0.5$).
- Khối 2 (Tích phân): $R_3 = 10\;\text{k}\Omega$, $C_1 = 0.1\;\mu\text{F}$, $R_4 = 10\;\text{k}\Omega$.

Kết quả tính toán:
1. Chu kỳ và tần số:
   $$T = \frac{4 \times 10\;\text{k}\Omega \times 10\;\text{k}\Omega \times 0.1\;\mu\text{F}}{20\;\text{k}\Omega} = 2.0\;\text{ms} \implies f = \frac{1}{2.0\;\text{ms}} = 500\;\text{Hz}$$
2. Ngõ ra sóng vuông (`VOUT_SQUARE`): $\pm 15\;\text{V}$ (lý tưởng) / $\pm 14.45\;\text{V}$ (`uA741` thực tế).
3. Ngõ ra sóng tam giác (`VOUT_TRIANGLE`):
   $$V_{tri,peak} = \pm \frac{10\;\text{k}\Omega}{20\;\text{k}\Omega} V_{sat} = \pm 0.5 \, V_{sat}$$
   - Với Op-Amp lý tưởng ($V_{sat} = 15\;\text{V}$): $V_{tri,peak} = \pm 7.50\;\text{V}$ ($15.0\;\text{V}_{pp}$).
   - Với `uA741` thực tế ($V_{sat} \approx 14.45\;\text{V}$): $V_{tri,peak} \approx \pm 7.23\;\text{V}$ ($14.45\;\text{V}_{pp}$).

---

### 4.5. Ảnh hưởng khi thay đổi $R$, $C$, $\pm V_{CC}$ và $V_{in}$ trong mạch Trực tiếp

#### A. Khi thay đổi các điện trở và tụ điện ($R_1, R_2, R_3, R_4, C_1$)

| Linh kiện thay đổi (Giả sử **TĂNG** giá trị) | Ảnh hưởng tới sóng vuông $V_{out,sq}$ | Ảnh hưởng tới sóng tam giác $V_{out,tri}$ | Giải thích vật lý & Giới hạn |
| :--- | :--- | :--- | :--- |
| **Tăng $R_3$** hoặc **Tăng $C_1$** | - Biên độ $\pm V_{sat}$ **không đổi**.<br/>- Chu kỳ $T$ **tăng** tuyến tính $\implies$ Tần số $f = \frac{R_2}{4 R_1 R_3 C_1}$ **giảm** tỉ lệ nghịch. | - Tần số $f$ **giảm** tỉ lệ nghịch.<br/>- **Biên độ đỉnh $V_{tri,peak} = \pm \frac{R_1}{R_2}V_{sat}$ GIỮ NGUYÊN KHÔNG ĐỔI!** | **Ưu điểm vượt trội của mạch trực tiếp:** Khi tăng $R_3$ hay $C_1$, tốc độ dốc giảm đi bao nhiêu lần thì thời gian tích phân tự động kéo dài bấy nhiêu lần cho tới khi chạm đúng ngưỡng $\pm \frac{R_1}{R_2}V_{sat}$! |
| **Tăng $R_1$** (vẫn giữ $R_1 < R_2$) | - Biên độ $\pm V_{sat}$ **không đổi**.<br/>- Chu kỳ $T$ **tăng** $\implies$ Tần số $f$ **giảm** tỉ lệ nghịch với $R_1$. | - **Biên độ đỉnh $V_{tri,peak} = \pm \frac{R_1}{R_2}V_{sat}$ TĂNG** tỉ lệ thuận với $R_1$.<br/>- Tần số $f$ **giảm** (vì phải quét quãng đường điện áp dài hơn với cùng độ dốc). | **Chú ý:** Nếu tăng $R_1 \ge R_2$, ngưỡng $\frac{R_1}{R_2}V_{sat} \ge V_{sat}$ $\implies$ `IC2` chạm bão hòa trước khi lật được `IC1`, **mạch ngừng dao động hoàn toàn**! |
| **Tăng $R_2$** | - Biên độ $\pm V_{sat}$ **không đổi**.<br/>- Chu kỳ $T$ **giảm** $\implies$ Tần số $f$ **tăng** tỉ lệ thuận với $R_2$. | - **Biên độ đỉnh $V_{tri,peak} = \pm \frac{R_1}{R_2}V_{sat}$ GIẢM** tỉ lệ nghịch với $R_2$.<br/>- Tần số $f$ **tăng** (do hai ngưỡng $\pm V_{UT}$ thu hẹp lại). | Dùng tỉ số $R_1/R_2$ để đặt biên độ sóng tam giác mong muốn trước, sau đó dùng $R_3$ (hoặc $C_1$) để đặt chính xác tần số $f$. |
| **Thay đổi $R_4$** | Không ảnh hưởng (lý tưởng). | Không ảnh hưởng (lý tưởng); bù dòng $I_B$ cho `IC2` thực tế khi chọn $R_4 = R_3$. | - |

#### B. Khi thay đổi nguồn cấp $\pm V_{CC}$ và điện áp điều khiển đầu vào $V_{in}$

1. **Thay đổi nguồn cấp đối xứng $\pm V_{CC}$ (thay đổi $\pm V_{sat}$):**
   - Tần số dao động $f = \frac{R_2}{4 R_1 R_3 C_1}$ **hoàn toàn KHÔNG ĐỔI**.
   - Biên độ cả hai sóng $V_{sq,peak} = \pm V_{sat}$ và $V_{tri,peak} = \pm \frac{R_1}{R_2}V_{sat}$ **tăng/giảm tỉ lệ thuận** với $V_{CC}$.

2. **Trường hợp 1 của $V_{in}$ — Đưa điện áp điều khiển $V_{in}$ vào chân đảo `IC1 (-)` của Schmitt Trigger (thay cho nối đất `0`):**
   - Áp dụng Op-Amp lý tưởng tại `IC1`: điểm lật xảy ra khi $V_1^+ = V_1^- = V_{in}$.
   - Từ KCL tại `IC1 (+)`:
     $$\frac{R_2 V_{tri} + R_1 V_{sq}}{R_1 + R_2} = V_{in} \implies V_{tri} = \left(1 + \frac{R_1}{R_2}\right) V_{in} - \frac{R_1}{R_2} V_{sq}$$
   - Hai ngưỡng lật trở thành:
     $$V_{UT} = \left(1 + \frac{R_1}{R_2}\right) V_{in} + \frac{R_1}{R_2} V_{sat}, \qquad V_{LT} = \left(1 + \frac{R_1}{R_2}\right) V_{in} - \frac{R_1}{R_2} V_{sat}$$
   - **Hệ quả:**
     - Hiệu số $V_{UT} - V_{LT} = \frac{2R_1}{R_2} V_{sat}$ **không đổi**, dòng nạp tụ $\pm \frac{V_{sat}}{R_3}$ cũng **không đổi** $\implies$ **Tần số $f$, hệ số lấp đầy $D = 50\%$ và biên độ đỉnh-đỉnh $V_{tri,pp}$ đều GIỮ NGUYÊN!**
     - Toàn bộ sóng tam giác chỉ **tịnh tiến mức một chiều (DC Offset)** lên/xuống một lượng bằng $+\left(1 + \frac{R_1}{R_2}\right)V_{in}$ (với điều kiện $\left|V_{UT}\right|, \left|V_{LT}\right| < V_{sat}$).

3. **Trường hợp 2 của $V_{in}$ — Đưa điện áp điều khiển $V_{in}$ vào chân không đảo `IC2 (+)` của Mạch tích phân (thay cho nối đất `0`, với $|V_{in}| < V_{sat}$):**
   - Đây chính là cấu trúc kinh điển biến mạch tạo sóng trực tiếp thành **Bộ tạo xung điều khiển bằng điện áp (VCO) & Điều chế độ rộng xung (PWM) / Tạo sóng răng cưa**!
   - Áp dụng **ngắn mạch ảo** tại `IC2`: $V_2^- = V_2^+ = V_{in}$.
   - Áp dụng **KCL + KVL** tại nút `IC2 (-)` (với $V_{in}$ là hằng số một chiều):
     $$\frac{V_{sq}(t) - V_{in}}{R_3} = -C_1 \frac{d(V_{in} - V_{tri}(t))}{dt} \implies \frac{dV_{tri}(t)}{dt} = -\frac{V_{sq}(t) - V_{in}}{R_3 C_1}$$
   - Khi $V_{sq} = +V_{sat}$: tốc độ sườn xuống là $\left|\frac{dV_{tri}}{dt}\right|_{down} = \dfrac{V_{sat} - V_{in}}{R_3 C_1} \implies$ thời gian sườn xuống:
     $$T_1 = \frac{V_{UT} - V_{LT}}{(V_{sat} - V_{in}) / (R_3 C_1)} = \frac{2 R_1 R_3 C_1}{R_2} \cdot \frac{V_{sat}}{V_{sat} - V_{in}}$$
   - Khi $V_{sq} = -V_{sat}$: tốc độ sườn lên là $\left|\frac{dV_{tri}}{dt}\right|_{up} = \dfrac{V_{sat} + V_{in}}{R_3 C_1} \implies$ thời gian sườn lên:
     $$T_2 = \frac{V_{UT} - V_{LT}}{(V_{sat} + V_{in}) / (R_3 C_1)} = \frac{2 R_1 R_3 C_1}{R_2} \cdot \frac{V_{sat}}{V_{sat} + V_{in}}$$
   - **Hệ quả toàn diện khi thay đổi $V_{in}$ ở chân `IC2 (+)`:**
     1. **Biên độ sóng vuông ($\pm V_{sat}$) và biên độ sóng tam giác ($\pm \frac{R_1}{R_2}V_{sat}$):** **GIỮ NGUYÊN KHÔNG ĐỔI**.
     2. **Độ đối xứng dạng sóng:** Khi $V_{in} > 0$, $T_1 > T_2$ $\implies$ sóng vuông có $D > 50\%$ theo quy luật tuyến tính:
        $$D = \frac{T_1}{T_1 + T_2} = \frac{1}{2}\left(1 + \frac{V_{in}}{V_{sat}}\right)$$
        còn sóng tam giác có sườn xuống thoải, sườn lên dốc (**biến thành sóng tam giác lệch / sóng răng cưa**). Khi $V_{in} < 0$, hiện tượng đảo ngược lại ($T_1 < T_2$, $D < 50\%$).
     3. **Chu kỳ và tần số dao động (hiệu ứng VCO):**
        $$T(V_{in}) = T_1 + T_2 = \frac{4 R_1 R_3 C_1}{R_2} \cdot \frac{1}{1 - \left(\dfrac{V_{in}}{V_{sat}}\right)^2} \implies f(V_{in}) = f_0 \left[1 - \left(\frac{V_{in}}{V_{sat}}\right)^2\right]$$
        Khi $|V_{in}|$ tăng từ $0$ tiến dần tới $V_{sat}$, tần số $f$ giảm dần và tiến về $0$ (mạch ngừng dao động nếu $|V_{in}| \ge V_{sat}$).

---

## 5. So Sánh Tổng Hợp Hai Mạch & Lưu Ý Thực Tế Trên Cadence PSpice

### 5.1. Bảng đối chiếu trực quan

| Tiêu chí so sánh | Mạch Gián Tiếp (`ref.png` / `indirect_square_triangle.cir`) | Mạch Trực Tiếp (`direct_square_triangle.cir`) |
| :--- | :--- | :--- |
| **Cấu trúc ghép nối** | Vòng hở 2 tầng nối tiếp: Đa hài tự kích (`IC1`) $\to$ Tích phân RC (`IC2`) | Vòng kín hồi tiếp toàn cục: Schmitt Trigger (`IC1`) $\leftrightarrow$ Tích phân RC (`IC2`) |
| **Số tụ điện định thời** | **2 tụ điện** ($C_1$ tạo dao động, $C_2$ tích phân) | **1 tụ điện duy nhất** ($C_1$ vừa tích phân vừa định thời) |
| **Công thức tần số $f$** | $f = \dfrac{1}{2 R_1 C_1 \ln\left(1 + \dfrac{2R_3}{R_2}\right)}$ | $f = \dfrac{R_2}{4 R_1 R_3 C_1}$ |
| **Biên độ đỉnh sóng tam giác** | $V_{tri,\max} = \dfrac{V_{sat}}{2}\dfrac{R_1 C_1}{R_4 C_2}\ln\left(1 + \dfrac{2R_3}{R_2}\right)$ (**phụ thuộc vào tần số**) | $V_{tri,peak} = \dfrac{R_1}{R_2} V_{sat}$ (**độc lập với tần số**) |
| **Khi chỉnh tần số (đổi $R, C$)** | Biên độ sóng tam giác **bị thay đổi theo** ($V_{tri,\max} \propto 1/f$), dễ bão hòa hoặc suy hao | Biên độ sóng tam giác **giữ nguyên không đổi** trên toàn dải tần |
| **Ổn định DC tầng tích phân** | **Bắt buộc có điện trở $R_5$** song song $C_2$ để chống bão hòa DC | **Tự ổn định DC** nhờ vòng kín Schmitt Trigger, không cần điện trở rò song song tụ |
| **Độ tuyến tính sóng tam giác** | Hơi cong nhẹ theo hàm mũ do ảnh hưởng của $R_5$ | Rất thẳng (nạp/xả bằng dòng hằng thuần túy qua tụ) |

---

### 5.2. Sai khác nhỏ khi kiểm tra thực tế với `uA741` trên Cadence PSpice

Khi bạn mở 2 file netlist trên **Cadence OrCAD X 25.1 — PSpice A/D** để chạy và chụp hình, bạn sẽ thấy kết quả bám rất sát tính toán lý thuyết kèm 3 hiệu ứng thực tế thú vị của vi mạch `uA741`:
1. **Điện áp bão hòa $\pm V_{sat}$:** Với nguồn $\pm 15\;\text{V}$, `V(VOUT_SQUARE)` đạt khoảng $\pm 14.45\;\text{V}$ (thay vì $\pm 15\;\text{V}$) do sụt áp trên tầng đệm BJT ngõ ra của `uA741`.
2. **Tốc độ tăng áp hữu hạn (Slew Rate $SR \approx 0.5\;\text{V/}\mu\text{s}$):** Cạnh lên và cạnh xuống của `V(VOUT_SQUARE)` mất khoảng $\Delta t_{edge} \approx \dfrac{28.9\;\text{V}}{0.5\;\text{V/}\mu\text{s}} \approx 58\;\mu\text{s}$ để chuyển trạng thái, làm chu kỳ thực tế trên PSpice dài hơn lý tưởng khoảng $2\%$ đến $4\%$ (tần số mạch gián tiếp $f_{indirect} \approx 440\;\text{Hz}$, tần số mạch trực tiếp $f_{direct} \approx 485\;\text{Hz}$).
3. **Quá trình xác lập ban đầu của mạch gián tiếp:** Trong mạch `indirect_square_triangle.cir`, do có nhánh ổn định DC $R_5 C_2 = 10\;\text{ms}$, sóng tam giác `V(VOUT_TRIANGLE)` sẽ tự động cân bằng về đối xứng hoàn hảo quanh $0\;\text{V}$ sau khoảng $35\;\text{ms}$ đến $40\;\text{ms}$. Khi chụp hình dạng sóng xác lập của mạch gián tiếp trong PSpice Probe, bạn nên phóng to (Zoom) cửa sổ thời gian từ **`40ms` đến `60ms`** (với mạch trực tiếp `direct_square_triangle.cir` thì sóng đã đối xứng ngay từ **`2ms` đến `25ms`**).

### 5.3. Hướng dẫn mở và chụp hình trên Cadence PSpice A/D

1. Mở phần mềm **PSpice A/D** (Cadence OrCAD X 25.1 trên máy tính này).
2. Chọn **File $\to$ Open**, đổi bộ lọc **Files of type** sang **`Circuit Files (*.cir)`**, sau đó mở lần lượt:
   - `indirect_square_triangle.cir` (Mạch gián tiếp)
   - `direct_square_triangle.cir` (Mạch trực tiếp)
3. Nhấn nút **Run** (biểu tượng tam giác xanh trên thanh công cụ).
4. Trong cửa sổ đồ thị **Probe**, nhấn phím **`Insert`** (hoặc vào **Trace $\to$ Add Trace**) và chọn đồng thời hai đường tín hiệu:
   - `V(VOUT_SQUARE)` — Sóng vuông ngõ ra
   - `V(VOUT_TRIANGLE)` — Sóng tam giác ngõ ra
   *(Có thể thêm `V(N_INV1)` và `V(N_POS1)` để quan sát trực quan quá trình tụ $C_1$ nạp/xả chạm ngưỡng lật $\pm \beta V_{sat}$!).*
