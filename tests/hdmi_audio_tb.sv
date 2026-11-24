`timescale 1ns/1ps
// Protocol-level regression; physical OSER10 is checked by Gowin implementation.
module OSER10(input PCLK,FCLK,RESET,D0,D1,D2,D3,D4,D5,D6,D7,D8,D9,output Q);
assign Q = D0;
endmodule
module TLVDS_OBUF(input I,output O,OB);
assign O=I; assign OB=~I;
endmodule

module hdmi_audio_tb;
    logic pixel=0, source=0, reset_n=0, ready=0;
    always #18.5185 pixel=~pixel;
    // Deliberately different phase/ratio to exercise the bundled-data CDC.
    initial begin #3; forever #9.1 source=~source; end
    VIDEO_IF video();
    assign video.DCLK=pixel;
    int x=0,y=0;
    always @(posedge pixel) begin
        if(x==854) begin x<=0; y<=y==524 ? 0 : y+1; end
        else x<=x+1;
    end
    assign video.HS_n=x>=62;
    assign video.VS_n=y>=2;
    assign video.R=8'(x); assign video.G=8'(y); assign video.B=8'(x^y);
    logic [15:0] left=0;
    always @(posedge source) left<=left+1;
    wire [15:0] right=~left;
    wire cp,cn; wire [2:0] dp,dn;
    BOARD_REV1_HDMI_AUDIO_OUT dut(.RESET_n(reset_n),.IN(video),.TMDS_READY(ready),
        .CLK_P(pixel),.CLK_S(pixel),.CLK_AUDIO_SOURCE(source),.AUDIO_L(left),.AUDIO_R(right),
        .TMDS_CLKP(cp),.TMDS_CLKN(cn),.TMDS_DATAP(dp),.TMDS_DATAN(dn));

    // Expected video payload is the unmodified v0.2.0 front end.
    logic expected_de; logic [23:0] expected_rgb;
    logic [2:0] enc_mode; logic [11:0] enc_island; logic [5:0] enc_control;
    logic [23:0] enc_rgb;
    always @(posedge pixel) begin
        expected_de <= dut.de;
        expected_rgb <= {dut.delay_r[0],dut.delay_g[0],dut.delay_b[0]};
        enc_mode <= dut.mode; enc_island <= dut.island_data;
        enc_control <= dut.control_data; enc_rgb <= dut.rgb;
    end
    function automatic logic [9:0] terc4(input logic [3:0] nibble);
        case(nibble)
          0:return 10'b1010011100; 1:return 10'b1001100011;
          2:return 10'b1011100100; 3:return 10'b1011100010;
          4:return 10'b0101110001; 5:return 10'b0100011110;
          6:return 10'b0110001110; 7:return 10'b0100111100;
          8:return 10'b1011001100; 9:return 10'b0100111001;
          10:return 10'b0110011100; 11:return 10'b1011000110;
          12:return 10'b1010001110; 13:return 10'b1001110001;
          14:return 10'b0101100011; 15:return 10'b1011000011;
        endcase
    endfunction
    function automatic logic [9:0] control_symbol(input logic [1:0] bits2);
        case(bits2)
          0:return 10'b1101010100; 1:return 10'b0010101011;
          2:return 10'b0101010100; 3:return 10'b1010101011;
        endcase
    endfunction
    function automatic byte decode_video(input logic [9:0] symbol);
        logic [7:0] qm, data_byte;
        qm=symbol[9] ? ~symbol[7:0] : symbol[7:0];
        data_byte[0]=qm[0];
        for(int i=1;i<8;i++) data_byte[i]=symbol[8] ? qm[i]^qm[i-1] : ~(qm[i]^qm[i-1]);
        return data_byte;
    endfunction
    logic [31:0] expected_audio[$];
    int received=0, sent=0, packets=0, audio_packets=0, acr_packets=0;
    int avi_packets=0, ai_packets=0, spd_packets=0, video_pixels=0;
    int iec_frame=0;
    int data_pixels=0, pre_pixels=0, guard_pixels=0;
    logic [31:0] hb=0;
    logic [63:0] sb[4];
    logic [2:0] prev_mode=0;
    int last_audio_cycle=-1, pixel_cycle=0;
    function automatic byte ecc64(input logic [63:0] codeword,input int bits);
        byte crc=0;
        for(int i=0;i<bits;i++) crc=(crc>>1)^((crc[0]^codeword[i])?8'h83:8'h00);
        return crc;
    endfunction
    task automatic check_packet;
        logic [31:0] expected;
        int sum;
        assert(data_pixels==32) else $fatal(1,"Island length %0d",data_pixels);
        assert(ecc64({32'd0,hb},32)==0) else $fatal(1,"Header BCH %h",hb);
        for(int j=0;j<4;j++) assert(ecc64(sb[j],64)==0) else $fatal(1,"Body BCH lane %0d",j);
        packets++;
        case(hb[7:0])
          1: begin
              acr_packets++;
              for(int j=0;j<4;j++) assert(sb[j][55:0]==56'h00180078690000) else $fatal(1,"ACR N/CTS");
          end
          2: begin
              audio_packets++;
              assert(hb[11:8]==4'hf) else $fatal(1,"Missing sample-present bits");
              for(int j=0;j<4;j++) begin
                  assert(expected_audio.size()>0) else $fatal(1,"Unexpected sample");
                  expected=expected_audio.pop_front();
                  assert({sb[j][47:32],sb[j][23:8]}==expected) else $fatal(1,"Lost/reordered stereo sample");
                  assert(sb[j][31:24]==0 && sb[j][7:0]==0) else $fatal(1,"16-bit alignment");
                  assert((^{sb[j][23:0],sb[j][51:48]})==0 && (^{sb[j][47:24],sb[j][55:52]})==0) else $fatal(1,"IEC parity");
                  assert(hb[20+j]==(iec_frame==0)) else $fatal(1,"IEC block-start counter");
                  assert(sb[j][50]==((192'h0202100004>>iec_frame)&1) && sb[j][54]==((192'h0202200004>>iec_frame)&1)) else $fatal(1,"IEC channel status");
                  iec_frame=iec_frame==191 ? 0 : iec_frame+1;
                  sent++;
              end
          end
          8'h82,8'h83,8'h84: begin
              sum=int'(hb[7:0])+int'(hb[15:8])+int'(hb[23:16]);
              for(int j=0;j<=int'(hb[23:16]);j++) sum+=int'(8'(sb[j/7]>>((j%7)*8)));
              assert((sum&255)==0) else $fatal(1,"InfoFrame checksum");
              if(hb[7:0]==8'h82) begin avi_packets++; assert(sb[0][39:32]==0) else $fatal(1,"Custom timing must use VIC 0"); end
              if(hb[7:0]==8'h83) spd_packets++;
              if(hb[7:0]==8'h84) ai_packets++;
          end
          0: ;
          default: $fatal(1,"Unknown packet type %h",hb);
        endcase
    endtask

    always @(negedge pixel) begin
        pixel_cycle++;
        if(!reset_n || !ready) begin
            expected_audio.delete(); received=0; sent=0; last_audio_cycle=-1; iec_frame=0;
            data_pixels=0; prev_mode=0; pre_pixels=0; guard_pixels=0;
        end else begin
            assert(!dut.u_picker.u_audio_fifo.overflow) else $fatal(1,"Audio FIFO overflow");
            for(int ch=0;ch<3;ch++) begin
                case(enc_mode)
                  0: assert(dut.symbols[ch]==control_symbol(enc_control[ch*2+:2])) else $fatal(1,"TMDS control");
                  1: assert(decode_video(dut.symbols[ch])==enc_rgb[ch*8+:8]) else $fatal(1,"TMDS video decode");
                  2: assert(dut.symbols[ch]==(ch==1 ? 10'b0100110011 : 10'b1011001100)) else $fatal(1,"Video guard");
                  3: assert(dut.symbols[ch]==terc4(enc_island[ch*4+:4])) else $fatal(1,"TERC4 encoding");
                  4: assert(dut.symbols[ch]==(ch==0 ? terc4({2'b11,enc_control[1:0]}) : 10'b0100110011)) else $fatal(1,"Island guard");
                endcase
            end
            assert(dut.mode==1 || !expected_de) else $fatal(1,"Video replaced by audio");
            if(dut.mode==1) begin
                video_pixels++;
                assert(expected_de && dut.rgb==expected_rgb) else $fatal(1,"Video pipeline changed");
            end
            if(dut.u_audio.sample_enable) begin
                assert(dut.u_audio.sample_word[1]==~dut.u_audio.sample_word[0]) else $fatal(1,"Torn stereo word");
                if(last_audio_cycle>=0) assert(pixel_cycle-last_audio_cycle>=560 && pixel_cycle-last_audio_cycle<=565) else $fatal(1,"Sample cadence");
                last_audio_cycle=pixel_cycle;
                expected_audio.push_back({dut.u_audio.sample_word[1],dut.u_audio.sample_word[0]}); received++;
            end
            if(dut.mode==0 && dut.control_data[4] && dut.control_data[2]) pre_pixels++;
            if(dut.mode==4) guard_pixels++;
            if(dut.mode==3) begin
                if(prev_mode!=3) begin
                    assert(pre_pixels==8 && guard_pixels==2) else $fatal(1,"Island preamble/guard %0d/%0d",pre_pixels,guard_pixels);
                    data_pixels=0; hb=0; for(int j=0;j<4;j++) sb[j]=0;
                end
                hb[data_pixels]=dut.island_data[2];
                for(int j=0;j<4;j++) begin
                    sb[j][data_pixels*2]=dut.island_data[4+j];
                    sb[j][data_pixels*2+1]=dut.island_data[8+j];
                end
                data_pixels++;
            end else if(prev_mode==3) begin
                check_packet(); pre_pixels=0; guard_pixels=0;
            end else if(dut.mode!=4) guard_pixels=0;
            prev_mode=dut.mode;
        end
    end
    initial begin
        repeat(10) @(negedge pixel); ready=1; reset_n=1;
        repeat(855*525*3) @(negedge pixel);
        assert(audio_packets>500 && acr_packets>30 && avi_packets>=2 && ai_packets>=2 && spd_packets>=2) else $fatal(1,"Missing packet types");
        assert(received-sent<12 && received-sent>=0) else $fatal(1,"Audio dropped");
        assert(video_pixels>720*480*2) else $fatal(1,"Missing active video");
        // Reset in the middle of an island, including all audio buffering state.
        wait(dut.mode==3); repeat(8) @(negedge pixel); reset_n=0; ready=0;
        repeat(20) @(negedge pixel); ready=1; reset_n=1;
        repeat(855*525) @(negedge pixel);
        assert(received-sent<12) else $fatal(1,"Reset recovery");
        $display("PASS HDMI: packets=%0d audio=%0d ACR=%0d AVI=%0d audioIF=%0d SPD=%0d videoPixels=%0d pendingSamples=%0d",packets,audio_packets,acr_packets,avi_packets,ai_packets,spd_packets,video_pixels,received-sent);
        $finish;
    end
endmodule
