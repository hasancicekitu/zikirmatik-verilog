`timescale 1ns/1ps
`default_nettype none

// Count input must be synchronous and debounced. A held press counts once.
module zikirmatik (
    input wire clk, reset, count,
    output wire [3:0] tens, ones,
    output wire [6:0] seg_tens, seg_ones
);
    reg previous;
    always @(posedge clk or posedge reset)
        if (reset) previous <= 1'b0;
        else previous <= count;

    wire tick = count & ~previous;
    wire carry;
    bcd_digit low (clk, reset, tick, ones, carry);
    bcd_digit high (clk, reset, carry, tens, );
    decoder_7segment left_display (tens, seg_tens);
    decoder_7segment right_display (ones, seg_ones);
endmodule

module bcd_digit (
    input wire clk, reset, enable,
    output reg [3:0] q,
    output wire carry
);
    assign carry = enable && (q == 4'd9);
    wire [3:0] d = (q >= 4'd9) ? 4'd0 : q + 4'd1;
    always @(posedge clk or posedge reset)
        if (reset) q <= 4'd0;
        else if (enable) q <= d;
endmodule

// Active high, seg[6:0] = abcdefg. Blank invalid BCD inputs.
module decoder_7segment(input wire [3:0] digit, output wire [6:0] seg);
    wire w, x, y, z;
    assign {w,x,y,z} = digit;
    wire a = w | y | (x & z) | (~x & ~z);
    wire b = ~x | (~y & ~z) | (y & z);
    wire c = x | ~y | z;
    wire d = w | (~x & ~z) | (~x & y) | (y & ~z) | (x & ~y & z);
    wire e = (~x & ~z) | (y & ~z);
    wire f = w | (x & ~y) | (x & ~z) | (~y & ~z);
    wire g = w | (~x & y) | (x & ~y) | (y & ~z);
    assign seg = digit <= 4'd9 ? {a,b,c,d,e,f,g} : 7'b0;
endmodule
`default_nettype wire
