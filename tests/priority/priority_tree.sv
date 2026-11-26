//
// t9990_sprite.sv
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


// Integration optimization, 2026: balanced lowest-index priority selection.
// COUNT must be a power of two; the V9990 sprite engine instantiates COUNT=16.
module T9990_SPRITE_PRIORITY_TREE #(parameter COUNT=16) (
    input wire VALID[0:COUNT-1],
    input wire [5:0] PA[0:COUNT-1],
    input wire [1:0] PRI[0:COUNT-1],
    output wire [5:0] OUT_PA,
    output wire [1:0] OUT_PRI
);
    wire [8:0] tree[1:2*COUNT-1];
    generate
        for(genvar i=0;i<COUNT;i=i+1) begin: leaf
            assign tree[COUNT+i]={VALID[i],PRI[i],PA[i]};
        end
        for(genvar i=1;i<COUNT;i=i+1) begin: branch
            assign tree[i]=tree[2*i][8] ? tree[2*i] : tree[2*i+1];
        end
    endgenerate
    assign OUT_PA=tree[1][8] ? tree[1][5:0] : 6'd0;
    assign OUT_PRI=tree[1][8] ? tree[1][7:6] : 2'b01;
endmodule
