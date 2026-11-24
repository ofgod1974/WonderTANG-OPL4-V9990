//
// board_rev1_tmds.sv
//
// BSD 3-Clause License
// 
// Copyright (c) 2024, Shinobu Hashimoto
// 
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
// 
// 1. Redistributions of source code must retain the above copyright notice, this
//    list of conditions and the following disclaimer.
// 
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
// 
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
// 
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//

`default_nettype none

/***********************************************************************
 * rev1 基板用 TMDS 出力モジュール
 ***********************************************************************/
module BOARD_REV1_HDMI_AUDIO_OUT #(
    parameter           V_ACTIVE = 480,
    parameter           V_SYNC = 2,
    parameter           V_BACKPORCH = 33,
    parameter           H_ACTIVE = 720,
    parameter           H_SYNC = 62,
    parameter           H_BACKPORCH = 7
)(
    input  wire         RESET_n,
    input wire CLK_AUDIO_SOURCE,
    input wire signed [15:0] AUDIO_L, AUDIO_R,
    VIDEO_IF.IN         IN,

    input  wire         TMDS_READY,
    input  wire         CLK_S,
    input  wire         CLK_P,
    output wire         TMDS_CLKP,
    output wire         TMDS_CLKN,
    output wire [2:0]   TMDS_DATAP,
    output wire [2:0]   TMDS_DATAN
);
    /***************************************************************
     * 
     ***************************************************************/
    logic [$bits(IN.R)-1:0]  in_r;
    logic [$bits(IN.G)-1:0]  in_g;
    logic [$bits(IN.B)-1:0]  in_b;
    logic                    in_hs_n;
    logic                    in_vs_n;

    always_ff @(posedge IN.DCLK) begin
        in_r <= IN.R;
        in_g <= IN.G;
        in_b <= IN.B;
        in_hs_n <= IN.HS_n;
        in_vs_n <= IN.VS_n;
    end

    /***************************************************************
     * HSYNC の検出
     ***************************************************************/
    logic prev_hs;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) prev_hs <= 1;
        else            prev_hs <= in_hs_n;
    end

    /***************************************************************
     * VSYNC の検出
     ***************************************************************/
    logic prev_vs;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) prev_vs <= 1;
        else            prev_vs <= in_vs_n;
    end

    /***************************************************************
     * クロックのカウント
     ***************************************************************/
    logic [9:0] h_cnt;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) begin
            h_cnt <= 0;
        end
        else if(prev_hs && !in_hs_n) begin
            h_cnt <= 0;
        end
        else begin
            h_cnt <= h_cnt + 1'd1;
        end
    end

    logic [9:0] v_cnt;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) begin
            v_cnt <= 0;
        end
        else if(prev_vs && !in_vs_n) begin
            v_cnt <= 0;
        end
        else if(prev_hs && !in_hs_n) begin
            v_cnt <= v_cnt + 1'd1;
        end
    end

    /***************************************************************
     * 輝度信号の遅延
     ***************************************************************/
    localparam DLY_COUNT = 1;
    reg [$bits(in_r)-1:0] delay_r[0:DLY_COUNT-1];
    reg [$bits(in_g)-1:0] delay_g[0:DLY_COUNT-1];
    reg [$bits(in_b)-1:0] delay_b[0:DLY_COUNT-1];
    BOARD_REV1_TMDS_OUT_DELAY u_dly0_r (.CLK(CLK_P), .IN(in_r), .OUT(delay_r[0]));
    BOARD_REV1_TMDS_OUT_DELAY u_dly0_g (.CLK(CLK_P), .IN(in_g), .OUT(delay_g[0]));
    BOARD_REV1_TMDS_OUT_DELAY u_dly0_b (.CLK(CLK_P), .IN(in_b), .OUT(delay_b[0]));

    /***************************************************************
     * DE 信号の生成
     ***************************************************************/
    logic de;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) de <= 00;
        else            de <= (v_cnt >= V_SYNC+V_BACKPORCH) && (v_cnt < V_SYNC+V_BACKPORCH+V_ACTIVE) &&
                              (h_cnt >= H_SYNC+H_BACKPORCH-1'd1) && (h_cnt < H_SYNC+H_BACKPORCH+H_ACTIVE-1'd1);
    end

    /***************************************************************
     * HSYNC 信号の生成
     ***************************************************************/
    logic hs;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) hs <= 0;
        else            hs <= h_cnt >= 0 && h_cnt < H_SYNC;
    end

    /***************************************************************
     * VSYNC 信号の生成
     ***************************************************************/
    logic vs;
    always_ff @(posedge CLK_P or negedge TMDS_READY) begin
        if(!TMDS_READY) vs <= 0;
        else            vs <= v_cnt >= 0 && v_cnt < V_SYNC;
    end

    /***************************************************************
     * TMDS へ出力
     ***************************************************************/
    wire reset = !TMDS_READY || !RESET_n;
    wire [15:0] audio_words [1:0];
    wire audio_enable;
    HDMI_AUDIO_CDC u_audio (
        .clk_source(CLK_AUDIO_SOURCE), .clk_pixel(CLK_P), .reset,
        .source_l(AUDIO_L), .source_r(AUDIO_R),
        .sample_word(audio_words), .sample_enable(audio_enable)
    );
    // Original 855-pixel line: active 68..787; one island fits in blanking.
    // Keep these signals registered together with the original DE and syncs.
    logic di = 0, di_guard = 0, di_pre = 0, v_guard = 0, v_pre = 0;
    wire active_line = v_cnt >= V_SYNC+V_BACKPORCH && v_cnt < V_SYNC+V_BACKPORCH+V_ACTIVE;
    always_ff @(posedge CLK_P) begin
        di <= !reset && h_cnt >= 802 && h_cnt < 834;
        di_guard <= !reset && ((h_cnt >= 800 && h_cnt < 802) || (h_cnt >= 834 && h_cnt < 836));
        di_pre <= !reset && h_cnt >= 792 && h_cnt < 800;
        v_guard <= !reset && active_line && h_cnt >= 66 && h_cnt < 68;
        v_pre <= !reset && active_line && h_cnt >= 58 && h_cnt < 66;
    end
    wire [23:0] header;
    wire [55:0] sub [3:0];
    wire [8:0] packet_data;
    wire [4:0] packet_counter;
    // Select before payload begins; header/body remain stable through ECC.
    packet_picker #(.VIDEO_ID_CODE(0), .VIDEO_RATE(27.0e6),
        .AUDIO_RATE(48000), .AUDIO_BIT_WIDTH(16),
        .VENDOR_NAME("ofgod"), .PRODUCT_DESCRIPTION("WonderTANG OPL4")) u_picker (
        .clk_pixel(CLK_P), .reset, .audio_sample_enable(audio_enable),
        .packet_done(di && packet_counter == 31),
        .video_field_end(h_cnt == 788 && v_cnt == 514),
        .packet_enable(!reset && h_cnt == 800), .packet_pixel_counter(packet_counter),
        .audio_sample_word(audio_words), .aspect_16_9(1'b0), .header, .sub
    );
    packet_assembler u_packet (.clk_pixel(CLK_P), .reset,
        .data_island_period(di), .header, .sub, .packet_data, .counter(packet_counter));
    logic [2:0] mode = 0;
    logic [23:0] rgb = 0;
    logic [5:0] control_data = 0;
    logic [11:0] island_data = 0;
    always_ff @(posedge CLK_P) begin
        mode <= reset ? 3'd0 : di_guard ? 3'd4 : di ? 3'd3 : v_guard ? 3'd2 : de ? 3'd1 : 3'd0;
        rgb <= {delay_r[0],delay_g[0],delay_b[0]};
        control_data <= reset ? 6'd0 : {1'b0,di_pre,1'b0,v_pre|di_pre,vs,hs};
        island_data <= {packet_data[8:1],1'b1,packet_data[0],vs,hs};
    end
    wire [9:0] symbols [2:0];
    for (genvar ch = 0; ch < 3; ch++) begin : encode
        tmds_channel #(.CN(ch)) u_encode (.clk_pixel(CLK_P),
            .video_data(rgb[ch*8+:8]), .data_island_data(island_data[ch*4+:4]),
            .control_data(control_data[ch*2+:2]), .mode, .tmds(symbols[ch]));
        wire serial;
        OSER10 u_ser (.Q(serial), .PCLK(CLK_P), .FCLK(CLK_S), .RESET(reset),
            .D0(symbols[ch][0]), .D1(symbols[ch][1]), .D2(symbols[ch][2]),
            .D3(symbols[ch][3]), .D4(symbols[ch][4]), .D5(symbols[ch][5]),
            .D6(symbols[ch][6]), .D7(symbols[ch][7]), .D8(symbols[ch][8]), .D9(symbols[ch][9]));
        TLVDS_OBUF u_buf (.I(serial), .O(TMDS_DATAP[ch]), .OB(TMDS_DATAN[ch]));
    end
    TLVDS_OBUF u_clkbuf (.I(CLK_P), .O(TMDS_CLKP), .OB(TMDS_CLKN));

endmodule

// 信号の1clk遅延
module BOARD_REV1_TMDS_OUT_DELAY (
    input wire CLK,
    input wire [7:0] IN,
    output reg [7:0] OUT
);
    always_ff @(posedge CLK) begin
        OUT <= IN;
    end
endmodule

`default_nettype wire
