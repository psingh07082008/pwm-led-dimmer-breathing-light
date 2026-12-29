// =============================================================================
// duty_select.v - Chooses manual brightness or breathing brightness
// =============================================================================
module duty_select (
    input  wire       mode_breathing,   // 0 = manual, 1 = breathing
    input  wire [6:0] manual_duty,
    input  wire [6:0] breathing_duty,
    output wire [6:0] duty_level
);

    wire [6:0] manual_clamped;

    assign manual_clamped = (manual_duty > 7'd100) ? 7'd100 : manual_duty;
    assign duty_level     = mode_breathing ? breathing_duty : manual_clamped;

endmodule
