package casio_sequencer_pack;
import uvm_pkg::*;
import casio_seq_item_pack:: * ;
`include "uvm_macros.svh"

class casio_sequencer extends uvm_sequencer #(casio_seq_item);
`uvm_component_utils(casio_sequencer)

function new(string name="casio_sequencer" , uvm_component parent = null);
super.new(name,parent);
endfunction

endclass

endpackage