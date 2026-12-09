# Systolic Array Matrix Multiplication Accelerator

**Project 08 of the Advanced VLSI Engineering Portfolio 2027**

Parameterized **N x N Output-Stationary Systolic Array** (`systolic_array.v`) with signed 16-bit fixed-point MAC Processing Elements (`pe_mac`), skewed systolic streaming, 32-bit accumulation, and verification against an independent Python reference model.

## Arithmetic & Fixed-Point Format
- Signed 16-bit two's-complement inputs (`Q16.0` integer / fixed-point scaled), `32-bit` signed accumulator per PE (`ACC_WIDTH = 32`).

## Running Simulation & Lint

```bash
verilator --lint-only -Wall rtl/systolic_array.v
iverilog -g2012 -Wall -o sim_sys.vvp rtl/systolic_array.v tb/systolic_tb.sv && vvp sim_sys.vvp
python3 scripts/ref_model.py
```

## License
MIT — see [LICENSE](LICENSE).
