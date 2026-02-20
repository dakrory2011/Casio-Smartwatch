package casio_agent_pack;
import uvm_pkg::* ;
import casio_config_pkg::*;
import casio_seq_item_pack::* ;
import casio_sequencer_pack::* ;
import casio_driver_pack::* ;
import casio_monitor_pack::* ;

`include "uvm_macros.svh"

class casio_agent extends uvm_agent;
`uvm_component_utils(casio_agent)
casio_sequencer sqr;
casio_driver drv;
casio_monitor mon;
casio_config_obj cfg;
 uvm_analysis_port#(casio_seq_item) agent_ap;

function new(string name="casio_agent" , uvm_component parent = null);
 super.new(name , parent);
 endfunction

 function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db#(casio_config_obj)::get(this,"","CFG" , cfg)) begin
`uvm_fatal("build-phase", "Failed to get Config Object") 
end
drv=casio_driver::type_id::create("drv", this);
mon=casio_monitor::type_id::create("mon" , this);
sqr=casio_sequencer::type_id::create("sqr" , this);
agent_ap= new("agent_ap", this);
 endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
drv.casio_driver_vif=cfg.casio_config_vif;
mon.casio_monitor_vif=cfg.casio_config_vif;
mon.mon_ap.connect(agent_ap);
drv.seq_item_port.connect(sqr.seq_item_export);
endfunction

endclass
endpackage