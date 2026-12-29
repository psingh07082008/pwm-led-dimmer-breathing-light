// =============================================================================
// sync_2ff.v - Generic 2-flip-flop synchronizer for asynchronous inputs
// =============================================================================
module sync_2ff #(
    parameter integer WIDTH = 1
)(
    input  wire             clk,
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);

    reg [WIDTH-1:0] s1;

    always @(posedge clk) begin
        s1 <= d;
        q  <= s1;
    end

endmodule
