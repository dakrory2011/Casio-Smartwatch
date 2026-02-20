package casio_driver_pack;
import uvm_pkg::*;
import casio_seq_item_pack::* ;
`include "uvm_macros.svh"

class casio_driver extends uvm_driver#(casio_seq_item);
`uvm_component_utils(casio_driver)
virtual casio_if casio_driver_vif;
casio_seq_item seq_item; 
uvm_event_pool pool;
uvm_event clk_event;

function new(string name = "casio_driver" , uvm_component parent = null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
  super.build_phase(phase);

  pool = uvm_event_pool::get_global_pool();
  clk_event = pool.get("CLOCK_EVENT");

endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);

 fork
    // Clock trigger thread
    forever begin
      @(negedge casio_driver_vif.clk);
      clk_event.trigger();
    end
  join_none

forever begin
seq_item = casio_seq_item::type_id::create("seq_item");
seq_item_port.get_next_item(seq_item);

casio_driver_vif.mode_btn=seq_item.mode_btn ;
casio_driver_vif.rst_n=seq_item.rst_n ;
casio_driver_vif.set_btn=seq_item.set_btn;
seq_item.clk=casio_driver_vif.clk;

@(negedge casio_driver_vif.clk);
seq_item_port.item_done();
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)

 end
endtask
endclass
endpackage