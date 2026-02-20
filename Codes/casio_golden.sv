module casio_golden(casio_if.GOLDEN c_if);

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
wire mode_edge = c_if.mode_btn & ~mode_btn_d;
wire set_edge  = c_if.set_btn & ~set_btn_d;
reg finish_set; // Indicates when time setting is done (after 4 digits set)
reg [1:0] digit_select; // 0-3 to select which digit to set

always @(posedge c_if.clk) begin
    mode_btn_d <= c_if.mode_btn;
    set_btn_d  <= c_if.set_btn;
end

localparam NORMAL     = 2'b00;
localparam SET_TIME   = 2'b01;
localparam SET_ALARM  = 2'b10;
localparam STOPWATCH  = 2'b11;

always @(posedge c_if.clk or negedge c_if.rst_n) begin
    if (~c_if.rst_n) begin
        cs <= NORMAL;
        counter <= 0;
        c_if.digit0_golden <= 0;
        c_if.digit1_golden <= 0;
        c_if.digit2_golden <= 0;
        c_if.digit3_golden <= 0;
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
             digit0_alarm = c_if.digit0_golden;
             digit1_alarm = c_if.digit1_golden;
             digit2_alarm = c_if.digit2_golden;
             digit3_alarm = c_if.digit3_golden;
             c_if.digit0_golden <= digit0_normal;
             c_if.digit1_golden <= digit1_normal;
             c_if.digit2_golden <= digit2_normal;
             c_if.digit3_golden <= digit3_normal;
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
always @(posedge c_if.clk or negedge c_if.rst_n) begin
    if (~c_if.rst_n) begin
        counter <= 0;
    end
    else begin
        case(cs)
            NORMAL: begin
                if (counter == 6'd59) begin
                    counter <= 0;
                    if (c_if.digit0_golden == 4'd9) begin
                        c_if.digit0_golden <= 0;
                        if (c_if.digit1_golden == 4'd5) begin
                            c_if.digit1_golden <= 0;
                            if (c_if.digit3_golden == 4'd2 && c_if.digit2_golden == 4'd3) begin
                                c_if.digit2_golden <= 0;
                                c_if.digit3_golden <= 0;
                            end
                            else if (c_if.digit2_golden == 4'd9) begin
                                c_if.digit2_golden <= 0;
                                c_if.digit3_golden <= c_if.digit3_golden + 1;
                            end
                            else
                                c_if.digit2_golden <= c_if.digit2_golden + 1;
                        end
                        else
                            c_if.digit1_golden <= c_if.digit1_golden + 1;
                    end
                    else
                        c_if.digit0_golden <= c_if.digit0_golden + 1;
                end
                else
                    counter <= counter + 1;
            end
        SET_TIME: begin
            if(digit_select == 3) begin
                if(set_edge) begin
                    if(c_if.digit3_golden<2)
                    c_if.digit3_golden <= c_if.digit3_golden +1 ;
                    else if(c_if.digit3_golden == 2)
                    c_if.digit3_golden <=0;
                end
            end
            else if (digit_select == 2) begin 
                if (set_edge) begin
                    if(c_if.digit2_golden<9 && c_if.digit3_golden<2)
                    c_if.digit2_golden <= c_if.digit2_golden +1 ;
                    else if(c_if.digit2_golden == 9 && c_if.digit3_golden<2)
                    c_if.digit2_golden <=0;
                    else if(c_if.digit3_golden == 2 && c_if.digit2_golden == 3)
                        c_if.digit2_golden <= 0;
                end
            end
            else if (digit_select == 1) begin 
                if (set_edge) begin
                    if(c_if.digit1_golden<5)
                    c_if.digit1_golden <= c_if.digit1_golden +1 ;
                    else if(c_if.digit1_golden == 5)
                    c_if.digit1_golden <=0;
                end
            end
            else if (digit_select == 0) begin 
                if (set_edge) begin
                    if(c_if.digit0_golden<9)
                    c_if.digit0_golden <= c_if.digit0_golden +1 ;
                    else if(c_if.digit0_golden == 9)
                    c_if.digit0_golden <=0;
                end
            end
        end

        SET_ALARM: begin
                digit0_normal <= c_if.digit0_golden;
                digit1_normal <= c_if.digit1_golden;
                digit2_normal <= c_if.digit2_golden;
                digit3_normal <= c_if.digit3_golden;
              if(digit_select == 3) begin
                if(set_edge) begin
                    if(c_if.digit3_golden<2 && c_if.digit2_golden<4)
                    c_if.digit3_golden <= c_if.digit3_golden +1 ;
                    else if(c_if.digit3_golden ==1 && (c_if.digit2_golden>4 || c_if.digit2_golden == 4))
                    c_if.digit3_golden <=0;

                end
            end
            else if (digit_select == 2) begin 
                if (set_edge) begin
                    if(c_if.digit2_golden<9 && c_if.digit3_golden<2)
                    c_if.digit2_golden <= c_if.digit2_golden +1 ;
                    else if(c_if.digit2_golden == 9 && c_if.digit3_golden<2)
                    c_if.digit2_golden <=0;
                    else if(c_if.digit3_golden == 2 && c_if.digit2_golden == 3)
                        c_if.digit2_golden <= 0;
                end
            end
            else if (digit_select == 1) begin 
                if (set_edge) begin
                    if(c_if.digit1_golden<5)
                    c_if.digit1_golden <= c_if.digit1_golden +1 ;
                    else if(c_if.digit1_golden == 5)
                    c_if.digit1_golden <=0;
                end
            end
            else if (digit_select == 0) begin 
                if (set_edge) begin
                    if(c_if.digit0_golden<9)
                    c_if.digit0_golden <= c_if.digit0_golden +1 ;
                    else if(c_if.digit0_golden == 9)
                    c_if.digit0_golden <=0;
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
                    c_if.digit0_golden <= digit0_sw;
                    c_if.digit1_golden <= digit1_sw;
                    c_if.digit2_golden <= digit2_sw;
                    c_if.digit3_golden <= digit3_sw;
                    end
                    else begin
                    sw_counter <= c_if.digit0_golden;
                    digit0_sw <= c_if.digit0_golden;
                    digit1_sw <= c_if.digit1_golden;
                    digit2_sw <= c_if.digit2_golden;
                    digit3_sw <= c_if.digit3_golden;

                    end

                    split_mode <= ~split_mode;
                end

                if (sw_running && !split_mode) begin

                    if (c_if.digit0_golden == 6'd09) begin
                         if (c_if.digit0_golden == 4'd9) begin
                        c_if.digit0_golden <= 0;
                        if (c_if.digit1_golden == 4'd5) begin
                            c_if.digit1_golden <= 0;
                            if (c_if.digit3_golden == 4'd5 && c_if.digit2_golden == 4'd9) begin
                                c_if.digit2_golden <= 0;
                                c_if.digit3_golden <= 0;
                            end
                            else if (c_if.digit2_golden == 4'd9) begin
                                c_if.digit2_golden <= 0;
                                c_if.digit3_golden <= c_if.digit3_golden + 1;
                            end
                            else
                                c_if.digit2_golden <= c_if.digit2_golden + 1;
                        end
                        else
                            c_if.digit1_golden <= c_if.digit1_golden + 1;
                    end
                    else
                        c_if.digit0_golden <= c_if.digit0_golden + 1;
                end
                else
                    c_if.digit0_golden <= c_if.digit0_golden+1;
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

        endcase
    end
end
assign c_if.alarm_trigger_golden = (c_if.digit0_golden == digit0_alarm) && (c_if.digit1_golden == digit1_alarm) && (c_if.digit2_golden == digit2_alarm) && (c_if.digit3_golden == digit3_alarm) && (cs == NORMAL);

endmodule