// SPDX-License-Identifier: GPL-3.0-or-later
// Stereo bundled-data handshake: 54 MHz mixer -> 27 MHz HDMI pixel domain.
// A request captures both channels in one source edge. The held word stays
// unchanged until the next request (562/563 pixel clocks later). ACK crosses
// two synchronizer registers before the held bus is sampled.
module HDMI_AUDIO_CDC (
    input wire clk_source, clk_pixel, reset,
    input wire signed [15:0] source_l, source_r,
    output logic [15:0] sample_word [1:0],
    output logic sample_enable = 0
);
    logic [1:0] source_reset = 2'b11, pixel_reset = 2'b11;
    always_ff @(posedge clk_source or posedge reset)
        if (reset) source_reset <= 2'b11;
        else source_reset <= {source_reset[0],1'b0};
    always_ff @(posedge clk_pixel or posedge reset)
        if (reset) pixel_reset <= 2'b11;
        else pixel_reset <= {pixel_reset[0],1'b0};

    logic [10:0] sample_count = 0;
    logic request = 0, acknowledge = 0;
    (* syn_preserve = 1, ASYNC_REG = "TRUE" *) logic [1:0] req_sync = 0, ack_sync = 0;
    logic [31:0] held_sample = 0;
    always_ff @(posedge clk_source) begin
        if (source_reset[1]) begin
            req_sync <= 0; acknowledge <= 0; held_sample <= 0;
        end else begin
            req_sync <= {req_sync[0],request};
            if (req_sync[1] != acknowledge) begin
                held_sample <= {source_r,source_l};
                acknowledge <= req_sync[1];
            end
        end
    end
    logic consumed = 0;
    always_ff @(posedge clk_pixel) begin
        if (pixel_reset[1]) begin
            sample_count <= 0; request <= 0; ack_sync <= 0;
            consumed <= 0; sample_enable <= 0;
            sample_word[0] <= 0; sample_word[1] <= 0;
        end else begin
            sample_count <= sample_count == 1124 ? 11'd0 : sample_count + 1'b1;
            // Two requests per 1125 clocks: exactly 48 kHz at 27 MHz.
            if (sample_count == 0 || sample_count == 562) request <= !request;
            ack_sync <= {ack_sync[0],acknowledge};
            sample_enable <= 0;
            if (ack_sync[1] != consumed) begin
                sample_word[0] <= held_sample[15:0];
                sample_word[1] <= held_sample[31:16];
                sample_enable <= 1;
                consumed <= ack_sync[1];
            end
        end
    end
endmodule
