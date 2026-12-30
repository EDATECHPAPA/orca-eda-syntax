# Timing constraints
create_clock -name core_clk -period 10.0 [get_ports clk]
set_input_delay -clock core_clk 1.2 [all_inputs]
set_false_path -from [get_ports reset_n] -to [all_registers]
