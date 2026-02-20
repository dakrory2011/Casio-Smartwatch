package casio_env_pkg;
import uvm_pkg::*;
import casio_agent_pack::* ;
import casio_coverage_collector_pack::* ;
import casio_scoreboard_pack::* ;
`include "uvm_macros.svh"

class casio_env extends uvm_env;
`uvm_component_utils(casio_env)

casio_coverage_collector cov;
casio_agent agent;
casio_scoreboard sb;

function new(string name="casio_env" , uvm_component parent = null);
super.new(name , parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
cov=casio_coverage_collector::type_id::create("cov" , this);
agent=casio_agent::type_id::create("agent" , this);
sb=casio_scoreboard::type_id::create("sb" , this);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
agent.agent_ap.connect(sb.sb_export);
agent.agent_ap.connect(cov.cov_export);

endfunction
endclass
endpackage