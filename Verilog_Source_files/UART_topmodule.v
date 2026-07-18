`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.07.2026 10:51:57
// Design Name: 
// Module Name: UART_topmodule
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module UART_topmodule(
input rst,input[7:0]data_in,input wr_en,clk,input rdy_clr,output rdy,output busy,output [7:0]data_out

    );
    
    wire rx_clk_en;//for collecting output of baud rate generator ex_enb signal
    wire tx_clk_en;//cinnecting output of baud rate genrator tx_enb signal
    
    wire tx_temp;//connecting output of tx module
    
    Baud_generator BG(clk,rst,tx_clk_en,rx_clk_en);
//    Inputs:

//clk (1 bit) – System clock
//rst (1 bit) – Reset signal

//Outputs:

//tx_clk_en (1 bit) – Transmitter baud enable pulse
//rx_clk_en (1 bit) – Receiver 16× baud enable pulse
    
    Transmitter TX(clk,wr_en,tx_clk_en,rst,data_in,tx_temp,busy);
//    Inputs:

//clk (1 bit) - System clock
//wr_en (1 bit) - Starts transmission
//tx_clk_en (1 bit) - Baud enable pulse
//rst (1 bit) - Reset signal
//data_in (8 bits) - Parallel data to transmit

//Outputs:

//tx_temp (1 bit) - UART serial transmit output
//busy (1 bit) - Transmitter busy status
    
    Receiver RX(clk,rst,tx_temp,rdy_clr,rx_clk_en,rdy,data_out);
//   Inputs:

//clk (1 bit) - System clock
//rst (1 bit) - Reset signal
//tx_temp (1 bit) - UART serial receive input
//rdy_clr (1 bit) - Clears the ready flag
//rx_clk_en (1 bit) - 16× baud enable pulse

//Outputs:

//rdy (1 bit) - Data received indication
//data_out (8 bits) - Received parallel data 
    
endmodule
