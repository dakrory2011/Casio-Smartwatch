package casio_seq_item_pack;
import uvm_pkg::*;  
`include "uvm_macros.svh"
 class casio_seq_item extends uvm_sequence_item;
    `uvm_object_utils(casio_seq_item)

 
    rand logic set_btn;
    rand logic mode_btn;
    rand logic rst_n;
    logic clk;


    logic [3:0] digit3; 
    logic [3:0] digit2; 
    logic [3:0] digit1; 
    logic [3:0] digit0; 
    logic alarm_trigger;

    logic [3:0] digit3_golden; 
    logic [3:0] digit2_golden; 
    logic [3:0] digit1_golden; 
    logic [3:0] digit0_golden; 
    logic alarm_trigger_golden;

   
    static bit prev_mode = 0;
    static bit prev_set  = 0;

    static int mode_cooldown = 0;
    static int set_cooldown  = 0;

    //CASIO_1
    constraint normal
    {
      rst_n == 1; 
      mode_btn ==0;
      set_btn ==0;  
    }

    //CASIO_2
    constraint set_time
     {
      mode_btn == 0; 
      rst_n==1;
      set_btn dist {1 := 80, 0 := 20}; 
     }

    //CASIO_3
    constraint stopwatch
      {
         mode_btn ==0;
         rst_n==1;
         set_btn dist {0 := 90, 1 := 10}; 
     }


    
    constraint c_cooldown {
      if (mode_cooldown > 0)
        mode_btn == 0;

      if (set_cooldown > 0)
        set_btn == 0;
    }

    function void post_randomize();

      if (mode_btn) begin
        mode_cooldown = 1; 
      end
      else if (mode_cooldown > 0) begin
        mode_cooldown--;
      end


      if (set_btn) begin
        set_cooldown = 1;  
      end
      else if (set_cooldown > 0) begin
        set_cooldown--;
      end
    
      prev_mode = mode_btn;
      prev_set  = set_btn;

    endfunction

  function new(string name = "casio_buttons_seq_item");
    super.new(name);
  endfunction

      endclass
endpackage