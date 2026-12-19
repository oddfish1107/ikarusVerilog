# Icarus Verilog Codespace & Local Workspace

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/oddfish1107/ikarusVerilog)

Workspace sẵn sàng để viết, biên dịch và mô phỏng mạch số bằng **Icarus Verilog** (`iverilog` + `vvp`) — hỗ trợ chạy trực tiếp trên **GitHub Codespaces** (không cần cài gì trên máy) **hoặc** cài đặt 1-click trên **Windows** bằng `install.bat`.

## 1. Chạy ngay trên GitHub Codespaces (Khuyên dùng)

1. Push thư mục này lên một repository GitHub của bạn.
2. Trên trang repository GitHub, bấm **Code** -> tab **Codespaces** -> **Create codespace on main**.
3. Codespaces sẽ tự động đọc `.devcontainer/devcontainer.json`, cài sẵn `iverilog`, `gtkwave`, `make`, các extension Verilog + xem sóng (VaporView, WaveTrace) và chạy kiểm thử tự động.
4. Trong terminal Codespaces, chạy:
   ```bash
   make all        # hoặc: ./run.sh all
   make counter    # tạo build/counter.vcd
   make alu        # tạo build/alu.vcd
   ```
5. Nhấp đúp vào `build/counter.vcd` hoặc `build/alu.vcd` ngay trong trình duyệt Codespaces để xem dạng sóng trực tiếp bằng **VaporView** / **WaveTrace**!

## 2. Cài đặt 1-click trên máy Windows (Local)

Nếu ai đó tải (hoặc `git clone`) dự án này về máy Windows:

1. Nhấp đúp vào file **`install.bat`** (hoặc chạy `install.bat` trong CMD/PowerShell).
2. Script sẽ tự động:
   - Kiểm tra xem máy đã có `iverilog` chưa.
   - Tải và cài đặt bộ **Icarus Verilog + GTKWave** chính thức vào `%LOCALAPPDATA%\Programs\iverilog`.
   - Tự động thêm vào biến môi trường `PATH` của người dùng.
   - Chạy kiểm thử toàn bộ `hello`, `counter`, `alu` để xác nhận hoạt động.

Sau đó chạy mô phỏng bất cứ lúc nào bằng PowerShell:
```powershell
.\run.ps1 all
.\run.ps1 counter -Wave   # Chạy mô phỏng và mở GTKWave
.\run.ps1 alu -Wave
```

> Trong VS Code (cả Codespaces lẫn Windows), nhấn **`Ctrl+Shift+B`** để chạy nhanh **Verilog: Run All**.

## 3. Cấu trúc thư mục

```text
icarus-verilog-workspace/
├── .devcontainer/
│   └── devcontainer.json  # Cấu hình GitHub Codespaces (tự cài iverilog + extensions)
├── .vscode/
│   ├── tasks.json         # Build/test tasks đa nền tảng (Codespaces Linux & Windows)
│   └── extensions.json    # Gợi ý extension Verilog & xem sóng .vcd
├── src/
│   ├── hello.v            # Module Hello World kiểm tra nhanh
│   ├── counter.v          # Bộ đếm đồng bộ 4-bit (reset & enable)
│   └── alu.v              # ALU 4-bit (ADD, SUB, AND, OR, XOR + cờ zero/carry)
├── tb/
│   ├── counter_tb.v       # Testbench tự kiểm tra cho counter -> build/counter.vcd
│   └── alu_tb.v           # Testbench tự kiểm tra cho ALU -> build/alu.vcd
├── install.bat            # File cài đặt 1-click cho Windows
├── Makefile               # Build/test nhanh cho GitHub Codespaces / Linux
├── run.sh                 # Script Bash chạy mô phỏng trên Codespaces / Linux
├── run.ps1                # Script PowerShell chạy mô phỏng trên Windows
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
3. Biên dịch và chạy:
   ```bash
   iverilog -g2005 -Wall -o build/mux2.vvp src/mux2.v tb/mux2_tb.v
   vvp build/mux2.vvp
   ```
