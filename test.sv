`timescale 1ns/1ps
module test;
    bit clk, reset, count;
    wire [3:0] tens, ones;
    wire [6:0] seg_tens, seg_ones, probe;
    reg [3:0] digit;
    zikirmatik dut(.*);
    decoder_7segment decoder(digit, probe);
    always #5 clk = ~clk;
    function automatic [6:0] glyph(input integer n);
        case(n)
            0: glyph=7'h7e;
            1: glyph=7'h30;
            2: glyph=7'h6d;
            3: glyph=7'h79;
            4: glyph=7'h33;
            5: glyph=7'h5b;
            6: glyph=7'h5f;
            7: glyph=7'h70;
            8: glyph=7'h7f;
            9: glyph=7'h7b;
            default: glyph=0;
        endcase
    endfunction
    task automatic check(input integer n);
        if (int'(tens) !== n/10 || int'(ones) !== n%10 ||
            seg_tens !== glyph(n/10) || seg_ones !== glyph(n%10))
            $fatal(1,"Expected %0d, got %h%h",n,tens,ones);
    endtask
    initial begin
        #1 reset=1;
        for (int i=0;i<16;i++) begin
            digit=i[3:0];
            #1;
            if (probe !== glyph(i)) $fatal(1,"decoder %0d",i);
        end
        @(negedge clk); check(0); reset=0;
        for (int i=1;i<=205;i++) begin
            count=1;
            repeat(3) begin @(negedge clk); check(i%100); end
            count=0;
            @(negedge clk); check(i%100);
        end
        #1 reset=1; count=1;
        #1 check(0);
        @(negedge clk); check(0);
        reset=0;
        @(negedge clk); check(1);
        $display("PASS: 16 decoder inputs, 205 presses, hold, rollover and reset");
        $finish;
    end
endmodule
