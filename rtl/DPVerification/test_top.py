import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ReadOnly, Timer
from test_spi_slave import spi_transfer_byte, wait_clk_cycles

async def reset(dut):
    dut.rst_n.value=0
    dut.mem_write.value=0
    dut.st_address.value=0
    dut.st_data.value=0
    dut.ld_addr.value=0
    await RisingEdge(dut.clk)
    dut.rst.n.value=1
    await RisingEdge(dut.clk)
# Matches your opcode map: 000 LD, 001 ST, 010 OR, 011 AND, 100 XOR, 101 ADD, 110 SUB, 111 BR
def encode_insn(op, rd, src):
    return ((op & 0x7) << 5) | ((rd & 0x3) << 3) | (src & 0x7)

@cocotb.test()
async def test_sys_alu_program(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset(dut)

    program = [
        encode_insn(0b000, 0, 0),  # LOAD r0, dmem[0]
        encode_insn(0b000, 1, 1),  # LOAD r1, dmem[1]
        encode_insn(0b101, 0, 1),  # ADD  r0, r1  (adjust src encoding if yours differs)
        encode_insn(0b001, 0, 2),  # STORE r0 -> dmem[2]
    ]

    # 1. Load instructions via SPI (replace with your load-mode pin or command header byte)
    for insn in program:
        await spi_transfer_byte(dut, insn, sclk_half_ns=50)

    # 2. Switch to run mode (if your top-level has one) and wait for execution
    await wait_clk_cycles(dut, 20)

    # 3. Extract the output byte strictly via SPI slave (MISO)
    # Send your read command or dummy byte depending on how tx_byte is fed
    result = await spi_transfer_byte(dut, 0x00, sclk_half_ns=50)

    # Use internal state only in the failure message for debugging
    # dbg_r0 = int(dut.dp.rf_inst.reg_file[0].value)
    assert result == 100, f"SPI readout expected 100, got {result}"