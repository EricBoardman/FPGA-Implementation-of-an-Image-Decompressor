# activate waveform simulation

view wave

# format signal names in waveform

configure wave -signalnamewidth 1
configure wave -timeline 0
configure wave -timelineunits us

# add signals to waveform

add wave -divider -height 20 {Top-level signals}
add wave -bin UUT/CLOCK_50_I
add wave -bin UUT/resetn
add wave UUT/top_state
add wave -uns UUT/UART_timer

add wave -divider -height 10 {SRAM signals}
add wave -uns UUT/SRAM_address
add wave -hex UUT/SRAM_write_data
add wave -bin UUT/SRAM_we_n
add wave -hex UUT/SRAM_read_data

add wave -divider -height 10 {M1 signals}
add wave UUT/m1_unit/m1_state
add wave -bin UUT/m1_unit/M1_start
add wave -bin UUT/m1_unit/M1_stop
add wave -uns UUT/m1_unit/SRAM_address
add wave -hex UUT/m1_unit/SRAM_write_data
add wave -bin UUT/m1_unit/SRAM_we_n

add wave -divider -height 10 {YUV}
add wave -hex UUT/m1_unit/U
add wave -hex UUT/m1_unit/V
add wave -hex UUT/m1_unit/U_prime
add wave -hex UUT/m1_unit/V_prime
add wave -hex UUT/m1_unit/Y_buf
add wave -hex UUT/m1_unit/U_buf
add wave -hex UUT/m1_unit/V_buf
add wave -bin UUT/m1_unit/U_read
add wave -bin UUT/m1_unit/last_U
add wave -bin UUT/m1_unit/last_V

add wave -divider -height 10 {counters}
add wave -uns UUT/m1_unit/Y_counter
add wave -uns UUT/m1_unit/U_counter
add wave -uns UUT/m1_unit/V_counter
add wave -uns UUT/m1_unit/RGB_counter
add wave -uns UUT/m1_unit/Y_counter_0
add wave -uns UUT/m1_unit/U_counter_0
add wave -uns UUT/m1_unit/V_counter_0
add wave -uns UUT/m1_unit/RGB_counter_0

add wave -divider -height 10 {multipliers}
add wave -hex UUT/m1_unit/mult1
add wave -hex UUT/m1_unit/mult2
add wave -hex UUT/m1_unit/mult3
add wave -hex UUT/m1_unit/mult4

add wave -divider -height 10 {RGB}
add wave -hex UUT/m1_unit/R_even
add wave -hex UUT/m1_unit/G_even
add wave -hex UUT/m1_unit/B_even
add wave -hex UUT/m1_unit/R_odd
add wave -hex UUT/m1_unit/G_odd
add wave -hex UUT/m1_unit/B_odd

add wave -divider -height 10 {VGA signals}
add wave -bin UUT/VGA_unit/VGA_HSYNC_O
add wave -bin UUT/VGA_unit/VGA_VSYNC_O
add wave -uns UUT/VGA_unit/pixel_X_pos
add wave -uns UUT/VGA_unit/pixel_Y_pos
add wave -hex UUT/VGA_unit/VGA_red
add wave -hex UUT/VGA_unit/VGA_green
add wave -hex UUT/VGA_unit/VGA_blue

