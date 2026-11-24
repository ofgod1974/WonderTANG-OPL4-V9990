// SPDX-License-Identifier: GPL-3.0-or-later
// Fixed-format 27 MHz / 48 kHz HDMI packet stream for WonderTANG.
// Packet formats and BCH polynomial follow hdl-util/hdmi by Sameer Puri
// (MIT; LICENSES/HDMI-MIT.txt), as carried by MoonTANG. This integration
// serializes only the changing PCM fields; static packets are a BSRAM ROM.
module HDMI_PACKET_STREAM (
    input wire clk, reset, di, packet_enable, video_field_end,
    input wire audio_sample_enable,
    input wire [15:0] audio_sample_word [1:0],
    output logic [4:0] counter = 0,
    output wire [8:0] packet_data
);
    localparam [2:0] P_NULL=0, P_ACR=1, P_AUDIO=2, P_AI=3, P_AVI=4, P_SPD=5;
    logic [2:0] packet_type = P_NULL;
    wire packet_done = di && counter == 31;
    wire audio_done = packet_done && packet_type == P_AUDIO;
    wire audio_ready;
    wire [23:0] words [3:0][1:0];
    wire overflow;
    HDMI_AUDIO_PACKET_FIFO u_audio_fifo (
        .clk, .reset, .sample_enable(audio_sample_enable), .sample_word(audio_sample_word),
        .packet_done(audio_done), .ready(audio_ready), .packet_word(words), .overflow
    );

    logic [14:0] acr_count = 0;
    logic acr_pending = 0, ai_sent = 0, avi_sent = 0, spd_sent = 0;
    wire acr_tick = acr_count == 26999;
    always_ff @(posedge clk) begin
        if (reset) begin
            counter <= 0; acr_count <= 0; acr_pending <= 0;
            ai_sent <= 0; avi_sent <= 0; spd_sent <= 0; packet_type <= P_NULL;
        end else begin
            counter <= di ? counter + 1'b1 : 5'd0;
            acr_count <= acr_tick ? 15'd0 : acr_count + 1'b1;
            if (acr_tick) acr_pending <= 1;
            if (video_field_end) begin
                ai_sent <= 0; avi_sent <= 0; spd_sent <= 0;
                packet_type <= P_NULL;
            end else if (packet_enable) begin
                if (acr_pending || acr_tick) begin packet_type <= P_ACR; acr_pending <= 0; end
                else if (audio_ready) packet_type <= P_AUDIO;
                else if (!ai_sent) begin packet_type <= P_AI; ai_sent <= 1; end
                else if (!avi_sent) begin packet_type <= P_AVI; avi_sent <= 1; end
                else if (!spd_sent) begin packet_type <= P_SPD; spd_sent <= 1; end
                else packet_type <= P_NULL;
            end
        end
    end
    // Read ahead by one pixel to compensate for synchronous BSRAM latency.
    (* syn_romstyle = "block_rom" *) logic [8:0] packet_rom [0:255];
    initial $readmemh("moon/hdmi/packet_templates.mem", packet_rom);
    wire [4:0] next_counter = di ? counter + 1'b1 : 5'd0;
    logic [8:0] static_word;
    always_ff @(posedge clk) static_word <= packet_rom[{packet_type,next_counter}];

    // Four IEC frames per packet, with 48 packets per 192-frame block.
    logic [5:0] iec_packet = 0;
    always_ff @(posedge clk) begin
        if (reset) iec_packet <= 0;
        else if (audio_done) iec_packet <= iec_packet == 47 ? 6'd0 : iec_packet + 1'b1;
    end
    logic [3:0] cs_l, cs_r;
    always_comb begin
        cs_l=0; cs_r=0;
        case (iec_packet)
            0: begin cs_l=4'h4; cs_r=4'h4; end // Consumer PCM, copyright not asserted.
            5: begin cs_l=4'h1; cs_r=4'h2; end // Channel numbers 1 and 2.
            6: begin cs_l=4'h2; cs_r=4'h2; end // 48 kHz.
            8: begin cs_l=4'h2; cs_r=4'h2; end // 16-bit word, 20-bit maximum.
            default: ;
        endcase
    end
    function automatic [7:0] ecc_bit(input [7:0] crc, input bit value);
        ecc_bit=(crc>>1)^((crc[0]^value) ? 8'h83 : 8'h00);
    endfunction
    function automatic [7:0] ecc_header(input [23:0] h);
        reg [7:0] crc;
        begin
            crc=0;
            for (int j=0;j<24;j++) crc=ecc_bit(crc,h[j]);
            ecc_header=crc;
        end
    endfunction
    localparam [31:0] HEADER_NORMAL={ecc_header(24'h000f02),24'h000f02};
    localparam [31:0] HEADER_START={ecc_header(24'h100f02),24'h100f02};
    wire [31:0] audio_header=iec_packet==0 ? HEADER_START : HEADER_NORMAL;
    wire [8:0] audio_data;
    assign audio_data[0]=audio_header[counter];
    for (genvar j=0;j<4;j++) begin : audio_subpacket
        wire [15:0] left_word=words[j][0][23:8];
        wire [15:0] right_word=words[j][1][23:8];
        wire pl=(^left_word)^cs_l[j];
        wire pr=(^right_word)^cs_r[j];
        wire [7:0] status_byte={pr,cs_r[j],2'b00,pl,cs_l[j],2'b00};
        logic [7:0] crc = 0;
        logic [1:0] pair_bits;
        always_comb begin
            case (counter[4:2])
                1,2: pair_bits=2'(left_word >> {counter[3],counter[1:0],1'b0});
                4,5: pair_bits=2'(right_word >> {counter[2:0],1'b0});
                6: pair_bits=2'(status_byte >> {counter[1:0],1'b0});
                7: pair_bits=2'(crc >> {counter[1:0],1'b0});
                default: pair_bits=0;
            endcase
        end
        always_ff @(posedge clk) begin
            if (reset || !di) crc <= 0;
            else if (packet_type == P_AUDIO && counter < 28)
                crc <= ecc_bit(ecc_bit(crc,pair_bits[0]),pair_bits[1]);
        end
        assign audio_data[j+1]=pair_bits[0];
        assign audio_data[j+5]=pair_bits[1];
    end
    assign packet_data=packet_type==P_AUDIO ? audio_data : static_word;
endmodule
