# Analisis Log LibreLane (Sky130)

Sumber: run `RUN_2026-12-10_08-33-38`, LibreLane v3.0.17, flow Classic, PDK sky130A, library `sky130_fd_sc_hd`, target clock 50 MHz (20 ns). Pembahasan lengkap ada di Bab VI laporan.

## 1. Signoff

Flow selesai 80 dari 80 tahap tanpa error.

| Pemeriksaan | Hasil |
|---|---|
| Antenna | 0 (Passed) |
| LVS | 0 (Passed) |
| DRC routing | 0 |
| DRC Magic | 0 |
| DRC KLayout | 0 |
| Pin tidak tersambung | 0 |

## 2. Statistik sel (Yosys)

| Kelompok | Jumlah sel | Luas (µm²) | Persentase luas |
|---|---|---|---|
| Flip-flop | 66 | 1.734,16 | 46,90% |
| Kombinasional | 225 | 1.963,13 | 53,10% |
| **Total** | **291** | **3.697,30** | **100%** |

**Bagian RTL mana yang paling banyak membuat sel?** Counter, yaitu `tl_tick_gen` (26 bit) dan `tl_debounce` (20 bit), bukan FSM. Kedua modul ini memakai 50 dari 66 flip-flop (75,8%).

## 3. Timing (OpenSTA, 9 corner)

| Metrik | Nilai |
|---|---|
| Setup worst slack | +10,944 ns (corner max_ss_100C_1v60) |
| Hold worst slack | +0,108 ns (corner min_ff_n40C_1v95) |
| Setup WNS / TNS | 0 / 0 |
| Hold WNS / TNS | 0 / 0 |
| Perkiraan Fmax | sekitar 110 MHz |

**Sel dan net mana yang membentuk jalur kritis?** Jalur dimulai dari net `timer[0]`, lewat buffer `fanout18`, lalu `or4b_2`, `a221o_2`, `o21a_2`, `or3_2`, `or4b_2`, dan `mux2_1`, sampai input D flip-flop `_510_`. Sel paling lambat adalah dua gerbang `or4b_2` (2,036 ns dan 1,645 ns).

## 4. Floorplan dan placement (OpenROAD)

| Metrik | Nilai |
|---|---|
| Die | 101,685 × 112,405 µm = 11.429,9 µm² |
| Core | 90,62 × 89,76 µm = 8.134,05 µm² |
| Utilisasi | 59,5% (target `FP_CORE_UTIL` 45%) |
| Jumlah instance | 1.490 (termasuk filler, decap, dan tap) |

**Apakah luas ditentukan oleh logika, I/O, atau routing?** Oleh logika. Luas sel dibagi target utilisasi, 3.697,296 / 0,45 = 8.216,2 µm², sangat dekat dengan luas core sebenarnya. Pin hanya 11, dan routing selesai tanpa pelanggaran DRC.

## 5. Daya (OpenROAD, corner nom_tt_025C_1v80)

| Kelompok | Total (µW) | Persentase |
|---|---|---|
| Clock | 145,901 | 50,4% |
| Sequential | 135,042 | 46,6% |
| Combinational | 8,825 | 3,0% |
| **Total** | **289,768** | **100%** |

Pembagian menurut jenis: internal 80,0%, switching 20,0%, leakage hampir nol (4,7 nW).

**Blok mana yang mendominasi daya, dan mengapa?** Pohon clock dan flip-flop, bersama-sama 97,0%. Sebanyak 66 flip-flop menerima clock 50 MHz di setiap siklus, sedangkan lampu dan state hanya berganti setiap detik.

## 6. Routing

Panjang kabel total 7.299 µm.

**Apakah layout bersih? Dari mana asal pelanggaran?** Layout bersih. DRC, LVS, dan antenna semuanya 0, jadi tidak ada pelanggaran yang perlu dilacak.
