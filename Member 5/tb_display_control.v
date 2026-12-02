`timescale 1ns/1ps
module tb_display_ctrl;
    reg [4:0] hour_count;
    reg [5:0] min_count, sec_count;
    wire [3:0] hour_tens, hour_ones, min_tens, min_ones, sec_tens, sec_ones;

    display_ctrl dut(
        .hour_count(hour_count), .min_count(min_count), .sec_count(sec_count),
        .hour_tens(hour_tens), .hour_ones(hour_ones),
        .min_tens(min_tens),   .min_ones(min_ones),
        .sec_tens(sec_tens),   .sec_ones(sec_ones)
    );

    task check(input [4:0] h, input [5:0] m, input [5:0] s);
        begin
            hour_count = h; min_count = m; sec_count = s;
            #1;
            $display("%0d%0d:%0d%0d:%0d%0d  (from %0d:%0d:%0d)",
                hour_tens, hour_ones, min_tens, min_ones, sec_tens, sec_ones,
                h, m, s);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_display_ctrl);
        check(0,  0,  0);    // expect 00:00:00
        check(9,  5,  3);    // expect 09:05:03
        check(14, 35, 48);   // expect 14:35:48 (PDF example)
        check(23, 59, 59);   // expect 23:59:59
        $finish;
    end
endmodule