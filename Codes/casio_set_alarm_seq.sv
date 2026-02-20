package casio_set_alarm_seq_pack;
import uvm_pkg:: * ;
import casio_seq_item_pack::* ;
`include "uvm_macros.svh"
class casio_set_alarm_seq extends uvm_sequence#(casio_seq_item);
`uvm_object_utils(casio_set_alarm_seq)

casio_seq_item seq_item;
virtual casio_if casio_vif;
uvm_event_pool pool;
uvm_event clk_event;

function new(string name= "casio_set_alarm_seq");
super.new(name);
endfunction

task body();

seq_item=casio_seq_item::type_id::create("seq_item");

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=1;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=0;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=1;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=0;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(100) begin
start_item(seq_item);
seq_item.constraint_mode(0);
seq_item.set_time.constraint_mode(1);
seq_item.mode_btn.rand_mode(0); 
assert(seq_item.randomize()) else `uvm_fatal("RANDOMIZE_FAIL","randomization failed");
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=1;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=0;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(100) begin
start_item(seq_item);
seq_item.constraint_mode(0); 
seq_item.set_time.constraint_mode(1);
seq_item.mode_btn.rand_mode(0); 
assert(seq_item.randomize()) else `uvm_fatal("RANDOMIZE_FAIL","randomization failed");
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=1;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=0;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(100) begin
start_item(seq_item);
seq_item.constraint_mode(0); 
seq_item.set_time.constraint_mode(1);
seq_item.mode_btn.rand_mode(0); 
assert(seq_item.randomize()) else `uvm_fatal("RANDOMIZE_FAIL","randomization failed");
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=1;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=0;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(100) begin
start_item(seq_item);
seq_item.constraint_mode(0); 
seq_item.set_time.constraint_mode(1);
seq_item.mode_btn.rand_mode(0); 
assert(seq_item.randomize()) else `uvm_fatal("RANDOMIZE_FAIL","randomization failed");
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=1;
seq_item.set_btn=0;
finish_item(seq_item);
end

repeat(2) begin
start_item(seq_item);
seq_item.rst_n=1;
seq_item.mode_btn=0;
seq_item.set_btn=0;
finish_item(seq_item);
end



endtask
endclass
endpackage
