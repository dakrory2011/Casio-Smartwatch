package casio_scoreboard_pack;
import uvm_pkg:: * ;
import casio_seq_item_pack ::* ;
`include "uvm_macros.svh"

class casio_scoreboard extends uvm_scoreboard;
`uvm_component_utils(casio_scoreboard)

virtual casio_if vif;
uvm_analysis_export#(casio_seq_item) sb_export;
uvm_tlm_analysis_fifo#(casio_seq_item) sb_fifo;
casio_seq_item seq_item;
integer correct_count =0;
integer error_count=0;

function new(string name = "casio_scoreboard" , uvm_component parent = null);
super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
sb_fifo= new("sb_fifo" , this);
sb_export= new("sb_export" , this);
endfunction

function void connect_phase (uvm_phase phase);
super.connect_phase(phase);
sb_export.connect(sb_fifo.analysis_export);
endfunction


task run_phase(uvm_phase phase);
super.run_phase(phase);

forever begin
sb_fifo.get(seq_item);
if(seq_item.digit3 === seq_item.digit3_golden 
&& seq_item.digit2 === seq_item.digit2_golden 
&& seq_item.digit1 === seq_item.digit1_golden 
&& seq_item.digit0 === seq_item.digit0_golden 
&& seq_item.alarm_trigger === seq_item.alarm_trigger_golden) 
correct_count++;
else begin
error_count++;
`uvm_info("run-phase" , $sformatf("Transaction Failed! , Digit 0 from DUT:%b , while Digit 0 from Golden: %b " , seq_item.digit0 , seq_item.digit0_golden) , UVM_NONE)
`uvm_info("run-phase" , $sformatf("Transaction Failed! , Digit 1 from DUT:%b , while Digit 1 from Golden: %b " , seq_item.digit1 , seq_item.digit1_golden) , UVM_NONE)
`uvm_info("run-phase" , $sformatf("Transaction Failed! , Digit 2 from DUT:%b , while Digit 2 from Golden: %b " , seq_item.digit2 , seq_item.digit2_golden) , UVM_NONE)
`uvm_info("run-phase" , $sformatf("Transaction Failed! , Digit 3 from DUT:%b , while Digit 3 from Golden: %b " , seq_item.digit3 , seq_item.digit3_golden) , UVM_NONE)
`uvm_info("run-phase" , $sformatf("Transaction Failed! , Alarm Trigger from DUT:%b , while Alarm Trigger from Golden: %b " , seq_item.alarm_trigger, seq_item.alarm_trigger_golden) , UVM_NONE)

end
end
endtask

function void report_phase (uvm_phase phase);
super.report_phase(phase);

`uvm_info("report-phase" , $sformatf("Number of Succesful Transaction: %d" , correct_count) , UVM_LOW)
`uvm_info("report-phase" , $sformatf("Number of Failed Transaction: %d" , error_count) , UVM_LOW)
endfunction

endclass
endpackage