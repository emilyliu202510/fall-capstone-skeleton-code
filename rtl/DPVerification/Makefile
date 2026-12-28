# Default module to test (override with: make TEST=pc)
TEST ?= alu

SIM ?= verilator
TOPLEVEL_LANG ?= verilog

# Paths to source folders (assuming cpu, spi_slave, and DP_verification are siblings)
CPU_DIR := $(abspath $(CURDIR)/../cpu)
SPI_DIR := $(abspath $(CURDIR)/../spi_slave)

SPI_SOURCES := $(SPI_DIR)/spi_synchronizer.sv \
               $(SPI_DIR)/spi_shift.sv \
               $(SPI_DIR)/spi_slave.sv

# Compile only the files needed for each test target
ifeq ($(TEST),spi_slave)
    VERILOG_SOURCES += $(SPI_SOURCES)
else ifeq ($(TEST),datapath)
    VERILOG_SOURCES += $(wildcard $(CPU_DIR)/*.sv) $(SPI_SOURCES)
else
    VERILOG_SOURCES += $(CPU_DIR)/$(TEST).sv
endif

TOPLEVEL = $(TEST)
COCOTB_TEST_MODULES = test_$(TEST)

# Save waveforms (set WAVES=0 on the command line to skip)
WAVES ?= 1

# Separate build folder per module so runs don't overwrite each other
SIM_BUILD = sim_build/$(TEST)

include $(shell cocotb-config --makefiles)/Makefile.sim

# Run all 8 testbenches in sequence with: make all_tests
ALL_TESTS := alu ctrl_unit dmem imem rf pc spi_slave datapath

.PHONY: all_tests
all_tests:
	@for t in $(ALL_TESTS); do \
		echo "=== Running TEST=$$t ==="; \
		$(MAKE) TEST=$$t || exit 1; \
	done