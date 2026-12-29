// =============================================================================
// pwm_user_control_top.v - Top module for the Boolean board
//   sw[6:0]  manual brightness (0..100, binary)
//   sw[7]    mode: 0 = manual dimmer, 1 = breathing light
//   sw[9:8]  breathing speed select (4 speeds)
//   btn[0]   reset (active high)
//   led[0]   PWM output (LD0)
// =============================================================================
module pwm_user_control_top #(
    parameter integer CLK_FREQ   = 100000000,
    parameter integer PWM_PERIOD = 100000,
    parameter integer INTERVAL_0 = 2,
    parameter integer INTERVAL_1 = 5,
    parameter integer INTERVAL_2 = 10,
    parameter integer INTERVAL_3 = 20
)(
    input  wire       clk,
    input  wire [9:0] sw,
    input  wire [0:0] btn,
    output wire [0:0] led
);

    wire rst;
    wire tick;
    wire [9:0] sw_s;                 // synchronized switches
    wire [6:0] breathing_duty;
    wire [6:0] duty_level;

    assign rst = btn[0];

    // 1. Synchronize all switches
    sync_2ff #(.WIDTH(10)) sw_sync_inst (
        .clk(clk),
        .d(sw),
        .q(sw_s)
    );

    // 2. Tick generator with 4 selectable speeds (sw[9:8])
    clock_divider_4speed #(
        .CLK_FREQ(CLK_FREQ),
        .INTERVAL_0(INTERVAL_0),
        .INTERVAL_1(INTERVAL_1),
        .INTERVAL_2(INTERVAL_2),
        .INTERVAL_3(INTERVAL_3)
    ) divider_inst (
        .clk(clk),
        .rst(rst),
        .speed_sel(sw_s[9:8]),
        .tick(tick)
    );

    // 3. Breathing brightness generator
    breathing_controller breathing_inst (
        .clk(clk),
        .rst(rst),
        .tick(tick),
        .duty_level(breathing_duty)
    );

    // 4. Manual (sw[6:0]) or breathing (sw[7])
    duty_select select_inst (
        .mode_breathing(sw_s[7]),
        .manual_duty(sw_s[6:0]),
        .breathing_duty(breathing_duty),
        .duty_level(duty_level)
    );

    // 5. PWM generation
    pwm_led_dimmer #(
        .PWM_PERIOD(PWM_PERIOD)
    ) dimmer_inst (
        .clk(clk),
        .rst(rst),
        .duty_level(duty_level),
        .led(led[0])
    );

endmodule
