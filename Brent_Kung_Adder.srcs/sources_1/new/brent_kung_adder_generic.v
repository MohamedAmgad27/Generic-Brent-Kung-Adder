`timescale 1ns / 1ps

module brent_kung_adder_generic #(parameter N = 64)(
    input  [N-1:0] A,
    input  [N-1:0] B,
    input  Cin,
    output [N-1:0] Sum,
    output Cout
);

localparam LOGN = $clog2(N);
localparam LEVELS = 2*LOGN - 1;

wire [N-1:0] g [0:LEVELS];
wire [N-1:0] p [0:LEVELS];
wire [N:0]   carry;

// Initial propagate and generate
assign p[0] = A ^ B;
assign g[0][0] = (A[0] & B[0]) | ((A[0] ^ B[0]) & Cin);
assign g[0][N-1:1] = A[N-1:1] & B[N-1:1];

assign carry = {g[LEVELS][N-1:0],Cin};

genvar i,j;

// UP sweep
generate
for (j = 1; j <= LOGN; j = j + 1) begin : UP    
    localparam integer step_up = 2**(j-1);
   
    for (i = 0; i < N; i = i + 1) begin : UP_COL     
        if (((i + 1) % (2 ** j)) == 0) begin
            Prefix_Computation_Unit PCU_UP (
                .g1(g[j-1][i]),
                .g0(g[j-1][i - step_up]),
                .p1(p[j-1][i]),
                .p0(p[j-1][i - step_up]),
                .g(g[j][i]),
                .p(p[j][i])
            ); 
        end 
        else begin
            assign g[j][i] = g[j-1][i];
            assign p[j][i] = p[j-1][i];
        end        
    end
end
endgenerate

// DOWN sweep
generate
for (j = LOGN+1; j <= LEVELS; j = j + 1) begin : DOWN   
    localparam integer step_down = 2**(LEVELS - j);
    
    for (i = 0; i < N; i = i + 1) begin : DOWN_COL    
        if (i >= step_down && ((i+1) % (2*step_down) == step_down)) begin
            Prefix_Computation_Unit PCU_DOWN (
                .g1(g[j-1][i]),
                .g0(g[j-1][i - step_down]),
                .p1(p[j-1][i]),
                .p0(p[j-1][i - step_down]),
                .g(g[j][i]),
                .p(p[j][i])
            );
        end 
        else begin
            assign g[j][i] = g[j-1][i];
            assign p[j][i] = p[j-1][i];
        end     
    end
end
endgenerate

// Final Sum
assign Sum  = p[0] ^ carry[N-1:0];
assign Cout = carry[N];

endmodule
