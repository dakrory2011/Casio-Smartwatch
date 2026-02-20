module casio
(
    input clk,           
    input rst_n,       
    input mode_btn,     
    input set_btn,       
    output reg [3:0] digit3, 
    output reg [3:0] digit2, 
    output reg [3:0] digit1, 
    output reg [3:0] digit0, 
    output  alarm_trigger
);

reg  [15:0] counter;
reg [15:0] sw_counter;   // Stopwatch internal counter
reg [1:0] cs, ns;
reg sw_running;          // 1 = counting, 0 = stopped
reg split_mode;          // 1 = digits frozen, 0 = display internal counter
reg [3:0] digit0_sw;
reg [3:0] digit1_sw;
reg [3:0] digit2_sw;
reg [3:0] digit3_sw;

reg [3:0] digit0_alarm;
reg [3:0] digit1_alarm;
reg [3:0] digit2_alarm;
reg [3:0] digit3_alarm;

reg [3:0] digit0_normal;
reg [3:0] digit1_normal;
reg [3:0] digit2_normal;
reg [3:0] digit3_normal;
// Edge detectors for buttons
reg mode_btn_d, set_btn_d;
wire mode_edge = mode_btn & ~mode_btn_d;
wire set_edge  = set_btn & ~set_btn_d;
reg finish_set; // Indicates when time setting is done (after 4 digits set)
reg [1:0] digit_select; // 0-3 to select which digit to set

always @(posedge clk) begin
    mode_btn_d <= mode_btn;
    set_btn_d  <= set_btn;
end

localparam NORMAL     = 2'b00;
localparam SET_TIME   = 2'b01;
localparam SET_ALARM  = 2'b10;
localparam STOPWATCH  = 2'b11;

always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        cs <= NORMAL;
        counter <= 0;
        digit0 <= 0;
        digit1 <= 0;
        digit2 <= 0;
        digit3 <= 0;
                digit0_sw <= 0;
        digit1_sw <= 0;
        digit2_sw <= 0;
        digit3_sw <= 0;
        sw_counter <= 0;
        sw_running <= 0;
        split_mode <= 0;
    end
    else begin
        cs <= ns;
    end
end

// Next state logic
always @(*) begin
    case(cs)
        NORMAL: begin
        ns = mode_edge ? SET_TIME : cs;
        if(ns == SET_TIME) begin
        finish_set = 0; 
        digit_select =3;
        end
        end
        SET_TIME: begin 
         ns = (mode_edge&finish_set) ? SET_ALARM : cs; 
         
         if(mode_edge) begin
             if(digit_select > 0)
                digit_select = digit_select - 1;
            else if(digit_select == 0) begin
                finish_set = 1;
            end
         end
         if(finish_set)
         digit_select = 3; // Reset for alarm setting
        end
        SET_ALARM : begin
            if(mode_edge&finish_set&digit_select == 0) begin
             ns = STOPWATCH;
             digit0_alarm = digit0;
             digit1_alarm = digit1;
             digit2_alarm = digit2;
             digit3_alarm = digit3;
             digit0 = digit0_normal;
             digit1 = digit1_normal;
             digit2 = digit2_normal;
             digit3 = digit3_normal;
            end
            else
                ns = cs;
             if(mode_edge) begin
             if(digit_select > 0)
                digit_select = digit_select - 1;
            else if(digit_select == 0) begin
                finish_set = 1;
            end
         end

        end
        STOPWATCH: begin
            if (!sw_running && mode_edge)
                ns = NORMAL;      // Go back to NORMAL if stopped
            else
                ns = cs;          // Stay in stopwatch otherwise
        end
        default: ns = NORMAL;
    endcase
end

// Main logic
always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
        counter <= 0;
    end
    else begin
        case(cs)
            NORMAL: begin
                if (counter == 6'd59) begin
                    counter <= 0;
                    if (digit0 == 4'd9) begin
                        digit0 <= 0;
                        if (digit1 == 4'd5) begin
                            digit1 <= 0;
                            if (digit3 == 4'd2 && digit2 == 4'd3) begin
                                digit2 <= 0;
                                digit3 <= 0;
                            end
                            else if (digit2 == 4'd9) begin
                                digit2 <= 0;
                                digit3 <= digit3 + 1;
                            end
                            else
                                digit2 <= digit2 + 1;
                        end
                        else
                            digit1 <= digit1 + 1;
                    end
                    else
                        digit0 <= digit0 + 1;
                end
                else
                    counter <= counter + 1;
            end
        SET_TIME: begin
            if(digit_select == 3) begin
                if(set_edge) begin
                    if(digit3<2)
                    digit3 <= digit3 +1 ;
                    else if(digit3 == 2)
                    digit3 <=0;
                end
            end
            else if (digit_select == 2) begin 
                if (set_edge) begin
                    if(digit2<9 && digit3<2)
                    digit2 <= digit2 +1 ;
                    else if(digit2 == 9 && digit3<2)
                    digit2 <=0;
                    else if(digit3 == 2 && digit2 == 3)
                        digit2 <= 0;
                end
            end
            else if (digit_select == 1) begin 
                if (set_edge) begin
                    if(digit1<5)
                    digit1 <= digit1 +1 ;
                    else if(digit1 == 5)
                    digit1 <=0;
                end
            end
            else if (digit_select == 0) begin 
                if (set_edge) begin
                    if(digit0<9)
                    digit0 <= digit0 +1 ;
                    else if(digit0 == 9)
                    digit0 <=0;
                end
            end
        end

        SET_ALARM: begin
                digit0_normal <= digit0;
                digit1_normal <= digit1;
                digit2_normal <= digit2;
                digit3_normal <= digit3;
              if(digit_select == 3) begin
                if(set_edge) begin
                    if(digit3<2 && digit2<4)
                    digit3 <= digit3 +1 ;
                    else if(digit3 ==1 && (digit2>4 || digit2 == 4))
                    digit3 <=0;

                end
            end
            else if (digit_select == 2) begin 
                if (set_edge) begin
                    if(digit2<9 && digit3<2)
                    digit2 <= digit2 +1 ;
                    else if(digit2 == 9 && digit3<2)
                    digit2 <=0;
                    else if(digit3 == 2 && digit2 == 3)
                        digit2 <= 0;
                end
            end
            else if (digit_select == 1) begin 
                if (set_edge) begin
                    if(digit1<5)
                    digit1 <= digit1 +1 ;
                    else if(digit1 == 5)
                    digit1 <=0;
                end
            end
            else if (digit_select == 0) begin 
                if (set_edge) begin
                    if(digit0<9)
                    digit0 <= digit0 +1 ;
                    else if(digit0 == 9)
                    digit0 <=0;
                end
            end
           
        end
            STOPWATCH: begin
        
                // Start/Stop toggle
                if (set_edge)
                    sw_running <= ~sw_running;

                // Split mode toggle only if running
                if (mode_edge && sw_running) begin
                    // split_mode <= ~split_mode;
                    if(split_mode) begin
                    digit0 <= digit0_sw;
                    digit1 <= digit1_sw;
                    digit2 <= digit2_sw;
                    digit3 <= digit3_sw;
                    end
                    else begin
                    sw_counter <= digit0;
                    digit0_sw <= digit0;
                    digit1_sw <= digit1;
                    digit2_sw <= digit2;
                    digit3_sw <= digit3;

                    end

                    split_mode <= ~split_mode;
                end

                if (sw_running && !split_mode) begin

                    if (digit0 == 6'd09) begin
                         if (digit0 == 4'd9) begin
                        digit0 <= 0;
                        if (digit1 == 4'd5) begin
                            digit1 <= 0;
                            if (digit3 == 4'd5 && digit2 == 4'd9) begin
                                digit2 <= 0;
                                digit3 <= 0;
                            end
                            else if (digit2 == 4'd9) begin
                                digit2 <= 0;
                                digit3 <= digit3 + 1;
                            end
                            else
                                digit2 <= digit2 + 1;
                        end
                        else
                            digit1 <= digit1 + 1;
                    end
                    else
                        digit0 <= digit0 + 1;
                end
                else
                    digit0 <= digit0+1;
            end

                if (split_mode) begin

                    digit0_sw <= sw_counter;
                      if (sw_counter == 6'd09) begin
                         if (sw_counter == 4'd9) begin
                        digit0_sw <= 0;
                        if (digit1_sw == 4'd5) begin
                            digit1_sw <= 0;
                            if (digit3_sw == 4'd5 && digit2_sw == 4'd9) begin
                                digit2_sw <= 0;
                                digit3_sw <= 0;
                            end
                            else if (digit2_sw == 4'd9) begin
                                digit2_sw <= 0;
                                digit3_sw <= digit3_sw + 1;
                            end
                            else
                                digit2_sw <= digit2_sw + 1;
                        end
                        else
                            digit1_sw <= digit1_sw + 1;
                    end
                    else
                        digit0_sw <= digit0_sw + 1;
                end
                else
                    sw_counter <= sw_counter+1;
  
                end
            end
        default : begin end
        
            
        endcase
    end
end
assign alarm_trigger = (digit0 == digit0_alarm) && (digit1 == digit1_alarm) && (digit2 == digit2_alarm) && (digit3 == digit3_alarm) && (cs == NORMAL);

`ifdef SIM

//CASIO_4
property p_reset_state;
  @(posedge clk)
  !rst_n |=> (cs == NORMAL);
endproperty
assert property(p_reset_state);

//CASIO_5
property p_reset_digits;
  @(posedge clk)
  !rst_n |=> (digit0==0 && digit1==0 && digit2==0 && digit3==0);
endproperty
assert property(p_reset_digits);

//CASIO_6
property p_normal_to_set_time;
  @(posedge clk)
  (cs==NORMAL && mode_edge) |=> (cs==SET_TIME);
endproperty
assert property(p_normal_to_set_time);

//CASIO_7
property p_set_time_to_alarm;
  @(posedge clk)
  (cs==SET_TIME && mode_edge && finish_set)
  |-> ##[1:6] (cs==SET_ALARM);
endproperty
assert property(p_set_time_to_alarm);

//CASIO_8
property p_hour_limit;
  @(posedge clk)
  (digit3 == 2) |-> (digit2 <= 3);
endproperty
assert property(p_hour_limit);


//CASIO_9
property p_rollover_24h;
  @(posedge clk)
  (cs==NORMAL &&
   digit3==2 && digit2==3 &&
   digit1==5 && digit0==9 &&
   counter==59)
  |=> (digit3==0 && digit2==0 && digit1==0 && digit0==0);
endproperty

assert property(p_rollover_24h);

//CASIO_10
property p_alarm_only_normal;
  @(posedge clk)
  alarm_trigger |-> (cs==NORMAL);
endproperty
assert property(p_alarm_only_normal);

//CASIO_11
property p_alarm_condition;
  @(posedge clk)
  (cs==NORMAL &&
   digit0==digit0_alarm &&
   digit1==digit1_alarm &&
   digit2==digit2_alarm &&
   digit3==digit3_alarm)
  |-> alarm_trigger;
endproperty
assert property(p_alarm_condition);

//CASIO_12
property p_no_increment_when_stopped;
  @(posedge clk)
  (cs==STOPWATCH && !sw_running)
  |=> (digit0 == $past(digit0) 
    && digit1 == $past(digit1)
    && digit2 == $past(digit2)
    && digit3 == $past(digit3));
endproperty
assert property(p_no_increment_when_stopped);

`endif
endmodule