// =============================================================================
// pwm_led_dimmer.v - PWM generator wrapper
// =============================================================================
module pwm_led_dimmer #(
    parameter integer PWM_PERIOD = 100000
)(
    input  wire clk,
    input  wire rst,
    input  wire [6:0] duty_level,
    output wire led
);

    wire [31:0] pwm_count;

    pwm_counter #(
        .PWM_PERIOD(PWM_PERIOD)
    ) counter_inst (
        .clk(clk),
        .rst(rst),
        .count(pwm_count)
    );

    pwm_comparator #(
        .PWM_PERIOD(PWM_PERIOD)
    ) comparator_inst (
        .count(pwm_count),
        .duty_level(duty_level),
        .pwm_out(led)
    );

endmodule
