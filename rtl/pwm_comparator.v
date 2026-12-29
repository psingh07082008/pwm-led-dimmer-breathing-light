// =============================================================================
// pwm_comparator.v - Compares counter with duty threshold
// =============================================================================
module pwm_comparator #(
    parameter integer PWM_PERIOD = 100000
)(
    input  wire [31:0] count,
    input  wire [6:0] duty_level,
    output reg pwm_out
);

    wire [31:0] threshold;

    assign threshold = (PWM_PERIOD / 100) * duty_level;

    always @(*) begin
        if (duty_level == 0)
            pwm_out = 1'b0;
        else if (duty_level >= 100)
            pwm_out = 1'b1;
        else if (count < threshold)
            pwm_out = 1'b1;
        else
            pwm_out = 1'b0;
    end

endmodule
