// =============================================================================
// pwm_counter.v - Free-running sawtooth counter for PWM
// =============================================================================
module pwm_counter #(
    parameter integer PWM_PERIOD = 100000
)(
    input  wire clk,
    input  wire rst,
    output reg [31:0] count
);

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
        end
        else if (count >= PWM_PERIOD - 1) begin
            count <= 0;
        end
        else begin
            count <= count + 1'b1;
        end
    end

endmodule
