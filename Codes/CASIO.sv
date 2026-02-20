module CASIO(casio_if.DUT c_if);

casio des(
.clk(c_if.clk),
.mode_btn(c_if.mode_btn),
.rst_n(c_if.rst_n),
.set_btn(c_if.set_btn),
.digit3(c_if.digit3),
.digit2(c_if.digit2),
.digit1(c_if.digit1),
.digit0(c_if.digit0),
.alarm_trigger(c_if.alarm_trigger)
);

endmodule