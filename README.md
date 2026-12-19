# Icarus Verilog Codespace & Local Workspace

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/oddfish1107/ikarusVerilog)

Workspace sẵn sàng để viết, biên dịch, mô phỏng mạch số bằng **Icarus Verilog** (`iverilog` + `vvp`) và xem dạng sóng siêu mượt bằng **Surfer Waveform Viewer** — hỗ trợ chạy trực tiếp trên **GitHub Codespaces** (không cần cài gì trên máy) **hoặc** cài đặt 1-click trên **Windows** bằng `install.bat`.

## 1. Chạy ngay trên GitHub Codespaces (Khuyên dùng)

1. Push thư mục này lên một repository GitHub của bạn.
2. Trên trang repository GitHub, bấm **Code** -> tab **Codespaces** -> **Create codespace on main**.
3. Codespaces sẽ tự động đọc `.devcontainer/devcontainer.json`, cài sẵn `iverilog`, `gtkwave`, `make`, các extension Verilog + xem sóng (**Surfer** `surfer-project.surfer`, **VaporView**, **WaveTrace**) và chạy kiểm thử tự động.
4. Trong terminal Codespaces, chạy:
   ```bash
   make all        # hoặc: ./run.sh all
   make counter    # tạo build/counter.vcd
   make alu        # tạo build/alu.vcd
   make gay_goy    # tạo build/gay_goy.vcd
   ```
5. Nhấp đúp vào `build/counter.vcd`, `build/alu.vcd` hoặc `build/gay_goy.vcd` ngay trong trình duyệt Codespaces để xem dạng sóng trực tiếp bằng **Surfer** (hoặc **VaporView** / **WaveTrace**)!

## 2. Cài đặt 1-click trên máy Windows (Local)

Nếu bạn tải (hoặc `git clone`) dự án này về máy Windows:

1. Nhấp đúp vào file **`install.bat`** (hoặc chạy `install.bat` trong CMD/PowerShell).
2. Script sẽ tự động:
   - Kiểm tra và cài đặt bộ **Icarus Verilog + GTKWave** chính thức vào `%LOCALAPPDATA%\Programs\iverilog`.
   - Kiểm tra và cài đặt **Surfer Waveform Viewer** (`surfer.exe`, giao diện hiện đại, zoom/pan cực nhanh) vào `%LOCALAPPDATA%\Programs\surfer`.
   - Tự động thêm cả `iverilog`, `gtkwave` và `surfer` vào biến môi trường `PATH` của người dùng.
   - Kiểm tra phiên bản `iverilog` và `surfer`, sau đó chạy kiểm thử toàn bộ `hello`, `counter`, `alu`, `gay_goy`.

Sau đó chạy mô phỏng bất cứ lúc nào bằng PowerShell:
```powershell
.\run.ps1 all
.\run.ps1 gay_goy -Wave                  # Chạy mô phỏng và mở bằng Surfer (mặc định)
.\run.ps1 counter -Wave                  # Mở bằng Surfer (tự fallback sang GTKWave nếu chưa cài Surfer)
.\run.ps1 alu -Wave -Viewer surfer       # Chỉ định mở bằng Surfer
.\run.ps1 alu -Wave -Viewer gtkwave      # Chỉ định mở bằng GTKWave
```

> Trong VS Code (cả Codespaces lẫn Windows):
> - Nhấn **`Ctrl+Shift+B`** để chạy nhanh **Verilog: Run All**.
> - Dùng **Terminal -> Run Task...** để chạy các task có sẵn như **Verilog: Run gay_goy + Surfer (Windows)**, **Verilog: Run Counter + Surfer (Windows)**, **Verilog: Run ALU + Surfer (Windows)**.
> - Hoặc bấm trực tiếp vào file `.vcd` trong thư mục `build/` để mở bằng extension **Surfer** (`surfer-project.surfer`) ngay trong VS Code.

## 3. Cấu trúc thư mục

```text
icarus-verilog-workspace/
├── .devcontainer/
│   └── devcontainer.json  # Cấu hình GitHub Codespaces (tự cài iverilog + Surfer & extensions)
├── .vscode/
│   ├── tasks.json         # Build/test tasks đa nền tảng (Codespaces Linux & Windows + Surfer)
│   └── extensions.json    # Gợi ý extension Verilog & xem sóng .vcd (Surfer, VaporView, WaveTrace)
├── src/
│   ├── hello.v            # Module Hello World kiểm tra nhanh
│   ├── counter.v          # Bộ đếm đồng bộ 4-bit (reset & enable)
│   ├── alu.v              # ALU 4-bit (ADD, SUB, AND, OR, XOR + cờ zero/carry)
│   └── gay_goy.v          # Mạch tổ hợp 4-bit kiểm tra chia hết cho 4 (0, 4, 8, 12)
├── tb/
│   ├── counter_tb.v       # Testbench tự kiểm tra cho counter -> build/counter.vcd
│   ├── alu_tb.v           # Testbench tự kiểm tra cho ALU -> build/alu.vcd
│   └── gay_goy_tb.v       # Testbench quét 16 trường hợp cho gay_goy -> build/gay_goy.vcd
├── install.bat            # File cài đặt 1-click Icarus Verilog + GTKWave + Surfer cho Windows
├── Makefile               # Build/test nhanh cho GitHub Codespaces / Linux
├── run.sh                 # Script Bash chạy mô phỏng trên Codespaces / Linux
├── run.ps1                # Script PowerShell chạy mô phỏng & mở Surfer/GTKWave trên Windows
├── .gitignore
└── README.md
```

## 4. Cách thêm module Verilog và testbench mới

1. Tạo file thiết kế trong `src/`, ví dụ `src/mux2.v`.
2. Tạo file testbench tương ứng trong `tb/mux2_tb.v`, nhớ thêm lệnh xuất sóng:
   ```verilog
   initial begin
       $dumpfile("build/mux2.vcd");
       $dumpvars(0, mux2_tb);
   end
   ```
3. Biên dịch, chạy và mở sóng bằng Surfer:
   ```bash
   iverilog -g2005 -Wall -o build/mux2.vvp src/mux2.v tb/mux2_tb.v
   vvp build/mux2.vvp
   surfer build/mux2.vcd
   ```
