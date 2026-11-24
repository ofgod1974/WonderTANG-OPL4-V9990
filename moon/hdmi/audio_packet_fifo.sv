// SPDX-License-Identifier: GPL-3.0-or-later
// Use one block RAM for the audio queue instead of three banks of FFs/muxes.
// Four samples are prefetched serially into a single packet register. That
// register stays frozen until the packet's last payload/ECC pixel is consumed.
module HDMI_AUDIO_PACKET_FIFO (
    input wire clk, reset, sample_enable, packet_done,
    input wire [15:0] sample_word [1:0],
    output logic ready = 0,
    output wire [23:0] packet_word [3:0][1:0],
    output logic overflow = 0
);
    (* syn_ramstyle = "block_ram" *) logic [31:0] memory [0:15];
    logic [3:0] write_ptr = 0, read_ptr = 0;
    logic [4:0] level = 0;
    logic [31:0] read_q;
    // Four parallel constant-address reads: avoid replicated distributed RAM.
    (* syn_ramstyle = "registers" *) logic [31:0] payload [0:3];
    logic collecting = 0, wait_read = 0;
    logic [1:0] read_index = 0;
    wire push = sample_enable && level < 16;
    wire pop = collecting && !wait_read;
    always_ff @(posedge clk) begin
        if (push) memory[write_ptr] <= {sample_word[1],sample_word[0]};
        read_q <= memory[read_ptr];
    end
    for (genvar j=0;j<4;j++) begin : packet_samples
        assign packet_word[j][0] = {payload[j][15:0],8'd0};
        assign packet_word[j][1] = {payload[j][31:16],8'd0};
    end
    always_ff @(posedge clk) begin
        if (reset) begin
            write_ptr <= 0; read_ptr <= 0; level <= 0;
            collecting <= 0; wait_read <= 0; read_index <= 0;
            ready <= 0; overflow <= 0;
        end else begin
            if (sample_enable && !push) overflow <= 1;
            if (push) write_ptr <= write_ptr + 1'b1;
            case ({push,pop})
                2'b10: level <= level + 1'b1;
                2'b01: level <= level - 1'b1;
                default: ;
            endcase
            if (packet_done) ready <= 0;
            if (!collecting) begin
                if (!ready && level >= 4) begin
                    collecting <= 1;
                    read_index <= 0;
                    wait_read <= 0;
                end
            end else if (wait_read) begin
                wait_read <= 0;
            end else begin
                payload[read_index] <= read_q;
                read_ptr <= read_ptr + 1'b1;
                if (read_index == 3) begin
                    ready <= 1;
                    collecting <= 0;
                end else begin
                    read_index <= read_index + 1'b1;
                    wait_read <= 1;
                end
            end
        end
    end
endmodule
