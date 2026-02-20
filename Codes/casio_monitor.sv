package casio_monitor_pack;
import uvm_pkg::* ;
import casio_seq_item_pack::* ;
`include "uvm_macros.svh"
class casio_monitor extends uvm_monitor;
 `uvm_component_utils(casio_monitor)

 virtual casio_if  casio_monitor_vif ;
 casio_seq_item seq_item;
 uvm_analysis_port#(casio_seq_item) mon_ap;
 function new(string name = "casio_monitor" , uvm_component parent = null);
 super.new(name, parent);
 endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
mon_ap=new("mon_ap" , this);
endfunction

task run_phase (uvm_phase phase);
super.run_phase(phase);
forever begin
seq_item=casio_seq_item::type_id::create("seq_item" , this);

@(negedge casio_monitor_vif.clk);

seq_item.mode_btn=casio_monitor_vif.mode_btn;
seq_item.rst_n=casio_monitor_vif.rst_n;
seq_item.set_btn=casio_monitor_vif.set_btn;
seq_item.clk=casio_monitor_vif.clk ;
seq_item.digit3=casio_monitor_vif.digit3;
seq_item.digit2=casio_monitor_vif.digit2;
seq_item.digit1=casio_monitor_vif.digit1;
seq_item.digit0=casio_monitor_vif.digit0;
seq_item.alarm_trigger=casio_monitor_vif.alarm_trigger;

seq_item.digit3_golden=casio_monitor_vif.digit3_golden;
seq_item.digit2_golden=casio_monitor_vif.digit2_golden;
seq_item.digit1_golden=casio_monitor_vif.digit1_golden;
seq_item.digit0_golden=casio_monitor_vif.digit0_golden;
seq_item.alarm_trigger_golden=casio_monitor_vif.alarm_trigger_golden;

mon_ap.write(seq_item);
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)
end
endtask
endclass
endpackage