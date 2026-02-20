vlib work
vlog -f src_files.list +define+SIM +cover=btf -covercells -sv
vsim -voptargs=+acc -assertdebug top -cover +assertcover
vlog -cover bcs -f src_files.list
add wave /top/c_if/*
run -all