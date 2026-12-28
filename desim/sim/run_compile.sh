#!/bin/bash
# Compile proyek traffic light untuk DESim (Questa).
# Dijalankan otomatis oleh DESim dari folder sim/ saat tombol Compile ditekan.

if [ -d work ]
then
	rm -r work
fi

vlib work
vlog -nolock ../tb/*.v
vlog -nolock -sv ../../src/tl_tick_gen.sv ../../src/tl_debounce.sv \
                 ../../src/traffic_light_core.sv ../Top.sv
