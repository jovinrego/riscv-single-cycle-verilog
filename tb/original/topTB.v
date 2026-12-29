

module topTB();

    reg clk = 1'b1, rst;

    TopMod Top(
        .clk(clk),
        .rst(rst)
    );


    always begin
        clk = ~clk;
        #50;
    end

    initial begin
        rst = 1'b0;
        #150;

        rst = 1'b1;
        #450;
        $finish;
    end

endmodule

