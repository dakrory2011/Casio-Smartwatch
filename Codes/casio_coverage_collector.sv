package casio_coverage_collector_pack;
import uvm_pkg::* ;
import casio_seq_item_pack ::* ;
`include "uvm_macros.svh"

class casio_coverage_collector extends uvm_component;
`uvm_component_utils(casio_coverage_collector)

casio_seq_item seq_item ;
uvm_analysis_export#(casio_seq_item) cov_export;
uvm_tlm_analysis_fifo#(casio_seq_item) cov_fifo;

covergroup CovGroup ;

//CASIO_13
cp_mode : coverpoint seq_item.mode_btn {
      bins mode_idle    = {0};
      bins mode_pressed = {1};
      bins mode_rise    = (0 => 1);
      bins mode_fall    = (1 => 0);
    }

//CASIO_14
    cp_set : coverpoint seq_item.set_btn {
      bins set_idle    = {0};
      bins set_pressed = {1};
      bins set_rise    = (0 => 1);
      bins set_fall    = (1 => 0);
    }

//CASIO_15
    cp_digit0 : coverpoint seq_item.digit0 {
      bins digit0_zero  = {0};
      bins digit0_mid   = {[1:8]};
      bins digit0_nine  = {9};
    }

//CASIO_16
    cp_digit1 : coverpoint seq_item.digit1 {
      bins digit1_zero  = {0};
      bins digit1_mid   = {[1:4]};
      bins digit1_five  = {5};
    }

//CASIO_17
    cp_digit2 : coverpoint seq_item.digit2 {
      bins digit2_zero  = {0};
      bins digit2_mid   = {[1:8]};
      bins digit2_nine  = {9};
    }

//CASIO_18
    cp_digit3 : coverpoint seq_item.digit3 {
      bins digit3_zero = {0};
      bins digit3_one  = {1};
      bins digit3_two  = {2};
    }

 //CASIO_19
    cp_midnight : coverpoint
      (seq_item.digit3 == 2 &&
       seq_item.digit2 == 3 &&
       seq_item.digit1 == 5 &&
       seq_item.digit0 == 9)
    {
      bins midnight_2359 = {1};
    }

//CASIO_2O
    cp_zero_time : coverpoint
      (seq_item.digit3 == 0 &&
       seq_item.digit2 == 0 &&
       seq_item.digit1 == 0 &&
       seq_item.digit0 == 0)
    {
      bins zero_0000 = {1};
    }

endgroup

function new(string name="casio_coverage_collector" , uvm_component parent = null);
super.new(name, parent);
CovGroup = new();
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
cov_export = new("cov_export" , this);
cov_fifo = new("cov_fifo" , this);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
cov_export.connect(cov_fifo.analysis_export);
endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
forever begin
cov_fifo.get(seq_item);

Sample();

end
endtask

task Sample();
    if(seq_item.rst_n==1)
    CovGroup.sample();
  endtask


endclass
endpackage