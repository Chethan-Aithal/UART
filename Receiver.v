`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.07.2026 10:18:38
// Design Name: 
// Module Name: Receiver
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


module Receiver(
input clk,rst,rx,rdy_clr,clk_en,output reg rdy,output reg [7:0]data_out
);

parameter start_state=2'b00;
parameter data_state=2'b01;
parameter stop_state=2'b10;
 
 reg[1:0]state=start_state;
 reg[3:0] sample=4'b0;
 reg[2:0]index=3'b0;
 reg[7:0]temp_register=8'b0;
 
always@(posedge clk)
begin
if(rst)
begin
state<=start_state;
sample<=0;
index<=0;
temp_register<=0;
data_out<=0;
rdy<= 0;
end

else
begin
if(rdy_clr)
rdy<=0;

if(clk_en)
begin
case(state)

start_state:
begin
if (rx == 0)
    sample<=sample+1'b1;
else
    sample<= 0;
    
    
if(sample==15)
begin
state<=data_state;
sample<=0;
index<=0;
temp_register<=0;
end
else
state<=start_state;
end

data_state:
begin
if(sample==4'h8)
begin
temp_register[index]<=rx;
index<=index+1'b1;
end
if(sample==15)
begin
    sample<=0;

    if(index==7)
        state<=stop_state;
end
else
    sample<=sample + 1;
end

stop_state:
begin
if(sample==15)
begin
state<=start_state;
data_out<=temp_register;
rdy<=1'b1;
sample<=0;
end
else
sample<=sample+1'b1;
end

default:
state<=start_state;
endcase
end
end
end
endmodule
