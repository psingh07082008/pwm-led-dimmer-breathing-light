`timescale 1ns / 1ps

module tb_pwm_user_control;

    reg        clk;
    reg  [9:0] sw;
    reg  [0:0] btn;
    wire [0:0] led;

    pwm_user_control_top #(
        .CLK_FREQ(100000),
        .PWM_PERIOD(100),
        .INTERVAL_0(1),
        .INTERVAL_1(2),
        .INTERVAL_2(3),
        .INTERVAL_3(4)
    ) dut (
        .clk(clk),
        .sw(sw),
        .btn(btn),
        .led(led)
    );

    // 100 MHz clock: 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // sw = {speed[1:0], mode, duty[6:0]}
    initial begin
        btn = 1'b1;
        sw  = 10'b0;
        repeat (10) @(posedge clk);
        @(negedge clk);
        btn = 1'b0;

        // Manual mode: fixed brightness
        sw = {2'b00, 1'b0, 7'd25};  #20000;
        sw = {2'b00, 1'b0, 7'd75};  #20000;
        sw = {2'b00, 1'b0, 7'd120}; #20000;   // clamps to 100
        sw = {2'b00, 1'b0, 7'd0};   #20000;

        // Breathing mode: all four speeds, about 2 breaths each
        sw = {2'b00, 1'b1, 7'd0};   #400000;
        sw = {2'b01, 1'b1, 7'd0};   #800000;
        sw = {2'b10, 1'b1, 7'd0};   #1200000;
        sw = {2'b11, 1'b1, 7'd0};   #1600000;

        $finish;
    end

    initial begin
        $monitor("Time=%0t sw=%b duty=%0d", $time, sw, dut.duty_level);
    end

endmodule
