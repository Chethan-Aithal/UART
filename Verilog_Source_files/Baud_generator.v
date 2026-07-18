`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.07.2026 23:12:21
// Design Name: 
// Module Name: Baud_generator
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

//For Baud rate 9600

module Baud_generator(
input clk,rst ,output tx_enb,rx_enb
    );
    reg [12:0]tx_counter=0;
    reg[9:0]rx_counter=0;
    
    always@(posedge clk)
    begin
    if(rst) 
    tx_counter<=0;
    
    else
    
    begin
    if(tx_counter==5208)
    tx_counter<=0;
    else
    tx_counter<=tx_counter+1'b1;
    end
    end
    
    always@(posedge clk)
    begin
    if(rst) 
    rx_counter<=0;
    
    else
    
    begin
    if(rx_counter==325)
    rx_counter<=0;
    else
    rx_counter<=rx_counter+1'b1;
    end
    end
    
    assign tx_enb=(tx_counter==0)?1'b1:1'b0;
    assign rx_enb=(rx_counter==0)?1'b1:1'b0;
    
endmodule
