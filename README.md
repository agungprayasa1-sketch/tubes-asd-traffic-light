# Pengendali Lampu Lalu Lintas Perempatan dengan Tombol Penyeberang Jalan

Tugas besar ACK3DAB3 Aplikasi Sistem Digital, Tema 6 (Control & Actuation).
Satu core SystemVerilog portabel, diuji di FPGA lalu dibawa sampai GDSII pada PDK Sky130.

**Kelompok N, kelas TK_48_06, S1 Teknik Komputer, Telkom University**

| Nama | Peran |
|---|---|
| Agung Prayasa NR | RTL designer dan physical designer |
| Qadlizaky Ermansyah | Verification engineer |
| Mahfud Rozaki Rahman | FPGA engineer |

Dosen pengampu: Hasbi Ash Shiddieqy, S.T., M.T.

## Struktur repository

| Folder | Isi |
|---|---|
| `src/` | RTL core portabel (.sv) |
| `tb/` | Testbench self-checking, golden model, waveform (.vcd) |
| `fpga/` | Wrapper vendor, constraint pin dan timing, bitstream, video demo |
| `desim/` | Wrapper untuk demo di emulator DESim |
| `librelane/` | `config.json` dan folder `runs/` terbaru |
| `docs/` | Laporan akhir, slide, analisis log, tabel FPGA vs ASIC |

## Cara menjalankan

Semua perintah dijalankan dari folder utama repository.

Simulasi:

```
python3 tb/golden_model.py
iverilog -g2012 -o tb/sim.vvp tb/traffic_light_tb.sv src/*.sv
vvp tb/sim.vvp
```

Lint:

```
verilator --lint-only -Wall --top-module traffic_light_core src/tl_tick_gen.sv src/tl_debounce.sv src/traffic_light_core.sv
```

FPGA (Quartus Prime Lite, MAX 10):

```
cd fpga
quartus_sh --flow compile traffic_light_fpga
```

ASIC (LibreLane, dari dalam nix-shell):

```
cd librelane
librelane config.json
```

## Ringkasan hasil

| Aspek | Hasil |
|---|---|
| Testbench | PASS, 8 skenario, 185 pengecekan, 0 salah |
| Cakupan FSM | 7 dari 7 state, 10 dari 10 transisi |
| FPGA MAX 10 | 121 LE, 65 register, Fmax 158,05 MHz |
| ASIC Sky130 | DRC 0, LVS 0, setup slack +10,944 ns, hold slack +0,108 ns |

Rinciannya ada di [analisis log LibreLane](docs/analisis_log_librelane.md) dan [tabel FPGA vs ASIC](docs/tabel_fpga_vs_asic.md).

## Pernyataan penggunaan AI

Kelompok menggunakan asisten AI Claude (Anthropic) sebagai alat bantu untuk menyusun draf kode, panduan alat, dan draf laporan. Spesifikasi sistem diputuskan oleh kelompok, dan seluruh kode dijalankan serta diperiksa oleh kelompok.
