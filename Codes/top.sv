import uvm_pkg::*;
import casio_test_pkg::*;
`include "uvm_macros.svh"
module top();

bit clk;

initial begin
clk=0;
forever
#5 clk=~clk;
end

casio_if c_if (clk);
CASIO DUT (c_if);
casio_golden GOLDEN (c_if);

initial begin
uvm_config_db#(virtual casio_if)::set(null, "uvm_test_top" ,"CASIO" , c_if) ;
run_test("casio_test");
end
endmodule