module TL_system (TL_A, TL_B, TL_C, clk, rst_n, PEDAST_SW, START, count,seg0,seg1); //

input PEDAST_SW, START, clk, rst_n; //
output [2:0] TL_A, TL_B, TL_C; // 
output [3:0] count ;// 
output [6:0] seg0,seg1;

TrafficLight(TL_A, TL_B, TL_C, clk, rst_n, PEDAST_SW, START, count);
binary_to_BCD (count, bcd1, bcd0);
BCD_to_7seg (bcd0,seg0);
BCD_to_7seg (bcd1,seg1);
convert20Hzto1Hz (clk,slow_clock);
debounce_TL (START,clk,PEDAST_SW,pb_out);

endmodule