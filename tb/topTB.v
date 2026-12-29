`timescale 1ns/1ps
module topTB;
    reg clk = 0;
    reg rst = 0;
    wire [3:0] led;
    TopMod Top(.clk(clk), .rst(rst), .led(led));
    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst = 1;
        @(negedge clk);
        if (Top.Register_File.Register[8] !== 32'd4)
            $fatal(1, "AND failed: x8 = %h", Top.Register_File.Register[8]);
        @(negedge clk);
        if (Top.Register_File.Register[23] !== 32'd5)
            $fatal(1, "OR failed: x23 = %h", Top.Register_File.Register[23]);
        $display("PASS: AND x8 = 4, OR x23 = 5");
        $finish;
    end
endmodule
