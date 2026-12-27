# Perbandingan FPGA vs ASIC

RTL core yang sama (`src/`) dijalankan di FPGA MAX 10 dan di alur ASIC Sky130. Pembahasan lengkap ada di Bab VI laporan.

| Aspek | FPGA (MAX 10, Quartus) | ASIC (Sky130, LibreLane) |
|---|---|---|
| Logika | 121 LE (120 fungsi kombinasional) | 225 sel kombinasional |
| Register | 65 | 66 flip-flop |
| Luas | 121 / 49.760 LE (< 1%) | Sel 3.697,30 µm²; core 8.134,05 µm²; die 11.429,9 µm² |
| Fmax | 158,05 MHz (Slow 85°C) | sekitar 110 MHz (corner max_ss_100C_1v60) |
| Timing di 50 MHz | Terpenuhi | Terpenuhi (setup +10,944 ns, hold +0,108 ns) |
| Jalur kritis | tidak dilaporkan | `timer[0]` → or4b / a221o / o21a / or3 / or4b → mux2 → FF (8,517 ns) |
| Daya | 116,76 mW (dinamis inti 1,34 mW) | 289,77 µW = 0,2898 mW (nom_tt) |
| Signoff | tidak ada | DRC 0, LVS 0, antenna 0 |

## Penyebab perbedaan

- **Logika:** satu LE berisi LUT 4-input yang bisa membentuk fungsi apa pun dari 4 input, sedangkan ASIC memakai gerbang tetap 2 sampai 4 input, sehingga jumlah selnya lebih banyak.
- **Register:** di FPGA ada 2 register reset synchronizer dari wrapper. Di ASIC, wrapper tidak ikut, tetapi Yosys menyimpan state dalam dua bentuk (one-hot 7 FF dan biner 3 FF).
- **Fmax:** LibreLane hanya mengoptimasi sampai target 20 ns tercapai, dan Fmax ASIC dihitung pada corner terburuk.
- **Daya:** sebagian besar daya FPGA adalah daya statis 90,02 mW karena seluruh chip tetap menyala, sedangkan ASIC hanya berisi sel yang dipakai. Perbandingan totalnya sekitar 403 kali.

Kedua angka daya adalah perkiraan tanpa data aktivitas sinyal.
