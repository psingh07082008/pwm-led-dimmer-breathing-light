// =============================================================================
// clock_divider_4speed.v - Tick generator with 4 selectable speeds
// =============================================================================
module clock_divider_4speed #(
    parameter integer CLK_FREQ   = 100_000_000,
    parameter integer INTERVAL_0 = 2,    // ms per step, speed 00
    parameter integer INTERVAL_1 = 5,    // ms per step, speed 01
    parameter integer INTERVAL_2 = 10,   // ms per step, speed 10
    parameter integer INTERVAL_3 = 20    // ms per step, speed 11
)(
    input  wire       clk,
    input  wire       rst,
    input  wire [1:0] speed_sel,
    output reg        tick
);

    reg [31:0] count;
    reg [31:0] limit;

    always @(*) begin
        case (speed_sel)
            2'b00:   limit = (CLK_FREQ / 1000) * INTERVAL_0;
            2'b01:   limit = (CLK_FREQ / 1000) * INTERVAL_1;
            2'b10:   limit = (CLK_FREQ / 1000) * INTERVAL_2;
            default: limit = (CLK_FREQ / 1000) * INTERVAL_3;
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
            tick  <= 0;
        end
        else if (count >= limit - 1) begin
            count <= 0;
            tick  <= 1'b1;
        end
        else begin
            count <= count + 1'b1;
            tick  <= 1'b0;
        end
    end

endmodule
