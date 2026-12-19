#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-all}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v iverilog >/dev/null 2>&1 || ! command -v vvp >/dev/null 2>&1; then
    echo "[ERROR] iverilog and/or vvp not found. Install with: sudo apt-get install -y iverilog" >&2
    exit 1
fi

mkdir -p build

run_target() {
    local name="$1"
    echo ""
    echo "=== Target: $name ==="
    case "$name" in
        hello)
            echo "[BUILD] iverilog -g2005 -Wall -o build/hello.vvp src/hello.v"
            iverilog -g2005 -Wall -o build/hello.vvp src/hello.v
            echo "[RUN]   vvp build/hello.vvp"
            vvp build/hello.vvp
            ;;
        counter)
            echo "[BUILD] iverilog -g2005 -Wall -o build/counter.vvp src/counter.v tb/counter_tb.v"
            iverilog -g2005 -Wall -o build/counter.vvp src/counter.v tb/counter_tb.v
            echo "[RUN]   vvp build/counter.vvp"
            vvp build/counter.vvp
            [ -f build/counter.vcd ] && echo "[VCD]   Generated build/counter.vcd"
            ;;
        alu)
            echo "[BUILD] iverilog -g2005 -Wall -o build/alu.vvp src/alu.v tb/alu_tb.v"
            iverilog -g2005 -Wall -o build/alu.vvp src/alu.v tb/alu_tb.v
            echo "[RUN]   vvp build/alu.vvp"
            vvp build/alu.vvp
            [ -f build/alu.vcd ] && echo "[VCD]   Generated build/alu.vcd"
            ;;
        gay_goy)
            echo "[BUILD] iverilog -g2005 -Wall -o build/gay_goy.vvp src/gay_goy.v tb/gay_goy_tb.v"
            iverilog -g2005 -Wall -o build/gay_goy.vvp src/gay_goy.v tb/gay_goy_tb.v
            echo "[RUN]   vvp build/gay_goy.vvp"
            vvp build/gay_goy.vvp
            [ -f build/gay_goy.vcd ] && echo "[VCD]   Generated build/gay_goy.vcd"
            ;;
        *)
            echo "[ERROR] Unknown target '$name'. Use: hello | counter | alu | gay_goy | all" >&2
            exit 1
            ;;
    esac
}

if [ "$TARGET" = "all" ]; then
    run_target hello
    run_target counter
    run_target alu
    run_target gay_goy
else
    run_target "$TARGET"
fi

echo ""
echo "Done."
