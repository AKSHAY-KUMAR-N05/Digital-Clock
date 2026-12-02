`timescale 1ns/1ps
module tb_digital_clock_top;
    reg clk, rst_n;
    wire [3:0] hour_tens, hour_ones, min_tens, min_ones, sec_tens, sec_ones;

    // CLK_FREQ_HZ=2 → 1 "second" = 2 clock cycles (fast!)
    digital_clock_top #(.CLK_FREQ_HZ(2)) dut (
        .clk(clk), .rst_n(rst_n),
        .hour_tens(hour_tens), .hour_ones(hour_ones),
        .min_tens(min_tens),   .min_ones(min_ones),
        .sec_tens(sec_tens),   .sec_ones(sec_ones)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    reg [5:0] prev_sec = 6'd0;
    integer tick_count = 0;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_digital_clock_top);
        rst_n = 0;
        repeat(3) @(posedge clk);
        rst_n = 1;
    end

    always @(posedge clk) begin
        if (rst_n && dut.sec_count != prev_sec) begin
            prev_sec <= dut.sec_count;
            tick_count = tick_count + 1;
            // Print: first 5 seconds, every hour boundary, last 10 seconds of day
            if (tick_count <= 5 || tick_count >= 86395 || (tick_count % 3600) == 0)
                $display("[%0t] tick=%0d  TIME = %0d%0d:%0d%0d:%0d%0d",
                    $time, tick_count,
                    hour_tens, hour_ones, min_tens, min_ones, sec_tens, sec_ones);
            if (tick_count >= 86404) begin
                $display("============================================");
                $display("PASS: Full 24-hour cycle + 4s ran successfully");
                $display("============================================");
                $finish;
            end
        end
    end
endmodule