# Systolic Array Matrix Multiplication Accelerator

## 1. Project Overview
A parameterized **N × N Output-Stationary Systolic Array** (`systolic_array.v`) with signed 16-bit fixed-point Multiply-Accumulate (MAC) Processing Elements (`pe_mac`), skewed systolic input streaming, 32-bit accumulation, and verification against an independent Python reference model.

## 2. Problem Statement
General-purpose CPUs suffer from memory-bandwidth bottlenecks on dense matrix multiplication (`C = A × B`); systolic arrays maximize data reuse by passing operands rhythmically across a 2D grid of local MAC units.

## 3. Architecture
- **`pe_mac`:** Computes `acc_out <= acc_out + (a_in * b_in)` while forwarding `a_out <= a_in` (East) and `b_out <= b_in` (South).
- **`systolic_array`:** Generates an `N × N` grid of `pe_mac` elements (`N=4`, `DATA_WIDTH=16`, `ACC_WIDTH=32`).

## 4. Block Diagram

```mermaid
flowchart LR
    A["Skewed A Rows"] -->|"a_in_vec"| PE["4x4 Grid of pe_mac Elements"]
    B["Skewed B Cols"] -->|"b_in_vec"| PE
    PE -->|"c_out_mat (16 x 32-bit)"| OUT["Accumulated Result Matrix C"]
```

## 5. RTL Module Descriptions
- `rtl/systolic_array.v` — Contains `pe_mac` and `systolic_array` (`N=4`, `DATA_WIDTH=16`, `ACC_WIDTH=32`).
- `scripts/ref_model.py` — Independent Python reference matrix multiplier (`matmul_q16`).

## 6. Design Methodology
- Output-stationary dataflow, parameterized `generate` grid, signed two's-complement arithmetic, and Verilator `-Wall` clean RTL.

## 7. Verification Methodology
- Independent Python reference model (`scripts/ref_model.py`) plus self-checking SystemVerilog testbench (`tb/systolic_tb.sv`) driving skewed `A` and `B` streams over `3*N` cycles and checking all `N × N` elements of `C`.

## 8. Test Scenarios
- Directed signed matrix test (diagonal `2`, off-diagonal `-1`).
- 10 randomized signed `4×4` matrix multiplications in RTL simulation + 20 randomized `4×4` checks in Python.

## 9. Simulation Instructions

```bash
python3 scripts/ref_model.py
verilator --lint-only -Wall rtl/systolic_array.v
iverilog -g2012 -Wall -o sim_sys.vvp rtl/systolic_array.v tb/systolic_tb.sv && vvp sim_sys.vvp
```

## 10. Actual Results
- **Python Reference Model:** `PYTHON SYSTOLIC REFERENCE MODEL PASSED (20 randomized 4x4 checks)`.
- **Verilator Lint:** 0 warnings/errors.
- **Simulation:** `ALL SYSTOLIC ARRAY TESTS PASSED (11 signed 4x4 matmuls verified)`.

## Simulation Waveforms

![4x4 Systolic Array Matrix Multiplication Waveform](docs/waveforms/systolic_array_matmul.png)

*Captured from genuine Icarus Verilog simulation (`systolic_tb.vcd`, `30.0–190.0 ns` window):*
- **Accumulator Clear & Skewed Streaming:** `clear_acc` (`40–50 ns`) resets all 16 PE accumulators, followed by 12 cycles of diagonally skewed signed operands on `a_in_vec[63:0]` and `b_in_vec[63:0]` (`60–130 ns`).
- **MAC Accumulation:** `c_out_mat[511:0]` updates cycle-by-cycle as partial products propagate across the 4×4 PE array to the final verified matrix product.

## 11. Known Limitations
- Signed 16-bit integer / fixed-point (`Q16.0`) inputs with `32-bit` accumulators (`N <= 16` avoids intermediate 32-bit overflow); external DMA/AXI4-Stream feeder is not included.

## 12. Future Improvements
- Add AXI4-Stream input/output wrappers and saturation/rounding logic for fractional fixed-point formats (`Q1.15`).

## 13. Tools and Versions
- **Verilator:** `5.032`
- **Icarus Verilog:** `-g2012 -Wall` (Ubuntu CI)
- **Python:** `3.x`

## 14. License
MIT — see [LICENSE](LICENSE).
