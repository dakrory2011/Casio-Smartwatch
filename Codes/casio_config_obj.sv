package casio_config_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
class casio_config_obj extends uvm_object;
`uvm_object_utils(casio_config_obj)

virtual casio_if casio_config_vif ;

function new(string name = "casio_config_obj");
super.new(name);
endfunction
endclass

endpackage