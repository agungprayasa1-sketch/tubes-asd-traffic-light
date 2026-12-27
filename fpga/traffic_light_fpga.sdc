# =====================================================================
# Constraint timing: traffic light di DE10-Lite
# =====================================================================

# Clock board 50 MHz -> periode 20 ns (sama dengan target LibreLane)
create_clock -name clk50 -period 20.000 [get_ports {MAX10_CLK1_50}]
derive_clock_uncertainty

# Tombol ditekan manusia dan LED dilihat manusia: tidak sinkron dengan
# clock, jadi jalurnya dikecualikan dari analisis timing
set_false_path -from [get_ports {KEY[*]}]
set_false_path -to   [get_ports {LEDR[*]}]
