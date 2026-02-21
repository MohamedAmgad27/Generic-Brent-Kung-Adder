`timescale 1ns / 1ps

module Prefix_Computation_Unit(
    input g1, g0,
    input p1, p0,
    output g, p
    );

assign g = g1 | (g0 & p1);
assign p = p0 & p1;

endmodule
