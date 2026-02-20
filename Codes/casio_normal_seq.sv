package casio_normal_seq_pack;
import uvm_pkg:: * ;
import casio_seq_item_pack::* ;
`include "uvm_macros.svh"
class casio_normal_seq extends uvm_sequence#(casio_seq_item);
`uvm_object_utils(casio_normal_seq)

casio_seq_item seq_item;

function new(string name= "casio_normal_seq");
super.new(name);
endfunction

task body();
seq_item=casio_seq_item::type_id::create("seq_item");

repeat(100000) begin
start_item(seq_item);
seq_item.constraint_mode(0);
seq_item.normal.constraint_mode(1);
assert(seq_item.randomize());
finish_item(seq_item);

end
endtask
endclass
endpackage
