interface casio_if(clk);

input clk;

         
    logic rst_n;       
    logic mode_btn;     
    logic set_btn;      
    logic [3:0] digit3; 
    logic [3:0] digit2; 
    logic [3:0] digit1; 
    logic [3:0] digit0; 
    logic  alarm_trigger;
    logic [3:0] digit3_golden; 
    logic [3:0] digit2_golden; 
    logic [3:0] digit1_golden; 
    logic [3:0] digit0_golden; 
    logic  alarm_trigger_golden;

modport DUT(input clk , rst_n ,mode_btn , set_btn ,
            output digit3, digit2, digit1, digit0, alarm_trigger);

modport GOLDEN (input clk , rst_n ,mode_btn , set_btn ,
            output digit3_golden, digit2_golden, digit1_golden, digit0_golden, alarm_trigger_golden);

endinterface