IVERILOG ?= iverilog
VVP      ?= vvp
FLAGS    ?= -g2005 -Wall
BUILD    ?= build

.PHONY: all hello counter alu gay_goy clean help

all: hello counter alu gay_goy

$(BUILD):
	mkdir -p $(BUILD)

hello: $(BUILD)
	$(IVERILOG) $(FLAGS) -o $(BUILD)/hello.vvp src/hello.v
	$(VVP) $(BUILD)/hello.vvp

counter: $(BUILD)
	$(IVERILOG) $(FLAGS) -o $(BUILD)/counter.vvp src/counter.v tb/counter_tb.v
	$(VVP) $(BUILD)/counter.vvp

alu: $(BUILD)
	$(IVERILOG) $(FLAGS) -o $(BUILD)/alu.vvp src/alu.v tb/alu_tb.v
	$(VVP) $(BUILD)/alu.vvp

gay_goy: $(BUILD)
	$(IVERILOG) $(FLAGS) -o $(BUILD)/gay_goy.vvp src/gay_goy.v tb/gay_goy_tb.v
	$(VVP) $(BUILD)/gay_goy.vvp

clean:
	rm -rf $(BUILD)

help:
	@echo "Available targets:"
	@echo "  make all      - Build and simulate hello, counter, alu, and gay_goy"
	@echo "  make hello    - Run hello.v"
	@echo "  make counter  - Run counter + counter_tb (outputs build/counter.vcd)"
	@echo "  make alu      - Run alu + alu_tb (outputs build/alu.vcd)"
	@echo "  make gay_goy  - Run gay_goy + gay_goy_tb (outputs build/gay_goy.vcd)"
	@echo "  make clean    - Remove build/ directory"
