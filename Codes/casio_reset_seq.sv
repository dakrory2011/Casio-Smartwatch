package casio_reset_seq_pack;
import uvm_pkg:: * ;
import casio_seq_item_pack::* ;
`include "uvm_macros.svh"
class casio_reset_seq extends uvm_sequence#(casio_seq_item);
`uvm_object_utils(casio_reset_seq)

casio_seq_item seq_item;

function new(string name = "casio_reset_seq");
super.new(name);
endfunction

task body();

seq_item=casio_seq_item::type_id::create("seq_item");
start_item(seq_item);

seq_item.rst_n=0;
seq_item.mode_btn=0;
seq_item.set_btn=0;

finish_item(seq_item);

endtask

endclass
endpackage