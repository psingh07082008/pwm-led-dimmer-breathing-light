// =============================================================================
// breathing_controller.v - Triangle-wave brightness generator
// =============================================================================
module breathing_controller (
    input  wire clk,
    input  wire rst,
    input  wire tick,
    output reg [6:0] duty_level
);

    reg fade_up;

    always @(posedge clk) begin
        if (rst) begin
            duty_level <= 0;
            fade_up    <= 1'b1;
        end
        else if (tick) begin
            if (fade_up) begin
                if (duty_level >= 100) begin
                    fade_up    <= 1'b0;
                    duty_level <= 99;
                end
                else begin
                    duty_level <= duty_level + 1'b1;
                end
            end
            else begin
                if (duty_level == 0) begin
                    fade_up    <= 1'b1;
                    duty_level <= 1;
                end
                else begin
                    duty_level <= duty_level - 1'b1;
                end
            end
        end
    end

endmodule
