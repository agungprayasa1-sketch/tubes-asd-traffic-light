#!/bin/bash
# Jalankan simulasi traffic light di DESim (Questa).
# Dijalankan otomatis oleh DESim dari folder sim/ saat tombol Start Simulation ditekan.
# File simfpga.vpi (backend DESim) harus ada di folder sim/ ini.

vsim -pli simfpga.vpi -t 1ns -c -do "run -all" tb
