package casio_test_pkg;
import uvm_pkg::*;
import casio_env_pkg::*;
import casio_normal_seq_pack::* ;
import casio_set_time_seq_pack ::* ;
import casio_reset_seq_pack::* ;
import casio_set_alarm_seq_pack ::* ;
import casio_stopwatch_seq_pack ::* ;
import casio_config_pkg ::*  ;
`include "uvm_macros.svh"

class casio_test extends uvm_test;

`uvm_component_utils(casio_test)

casio_config_obj cfg ;
casio_env env;
virtual casio_if  vif;
casio_normal_seq normal_seq;
casio_reset_seq reset_seq;
casio_set_time_seq set_seq;
casio_set_alarm_seq set_alarm_seq;
casio_stopwatch_seq stopwatch_seq;

function new(string name = "casio_test" ,uvm_component parent = null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
env = casio_env::type_id::create("env" , this);
cfg= casio_config_obj::type_id::create("casio_config_obj_test" , this);
normal_seq = casio_normal_seq::type_id::create("normal_seq", this);
reset_seq = casio_reset_seq::type_id::create("reset_seq" , this);
set_seq = casio_set_time_seq::type_id::create("set_seq" , this);
set_alarm_seq = casio_set_alarm_seq::type_id::create("set_alarm_seq" , this);
stopwatch_seq = casio_stopwatch_seq::type_id::create("stopwatch_seq" , this);

if(!uvm_config_db #(virtual casio_if)::get(this, "" ,"CASIO" , cfg.casio_config_vif ) ) begin
`uvm_fatal("build_phase" , "failed to get virtual interface") end

uvm_config_db #(casio_config_obj)::set(this,"*" ,"CFG" , cfg);
endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);

reset_seq.start(env.agent.sqr);
`uvm_info("run-phase" , "Reset Sequence Started" , UVM_LOW)
 normal_seq.start(env.agent.sqr);
 `uvm_info("run-phase" , "Normal Sequence Started" , UVM_LOW)
set_seq.start(env.agent.sqr);
`uvm_info("run-phase" , "Set Time Sequence Started" , UVM_LOW)
set_alarm_seq.start(env.agent.sqr);
`uvm_info("run-phase" , "Set Alarm Sequence Started" , UVM_LOW)
stopwatch_seq.start(env.agent.sqr);
`uvm_info("run-phase" , "Stopwatch Sequence Started" , UVM_LOW)

phase.drop_objection(this);
endtask
endclass
endpackage