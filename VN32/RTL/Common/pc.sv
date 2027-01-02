// [Program Counter]
//  This file describes the processor's simple counter.
//  Describe difficulty: 2/10 [★★★]

// [License]
//  [*] Copyright Dreamy-source 2026.    
//  | This source describes Open Hardware and is licensed under the CERN-OHL-S v2.
//  | You may redistribute and modify this source and make products using it under
//  |-> the terms of the CERN-OHL-S v2 (https://ohwr.org/cern_ohl_s_v2.txt).
//  [*] This source is distributed WITHOUT ANY EXPRESS OR IMPLIED WARRANTY,
//  |-> INCLUDING OF MERCHANTABILITY, SATISFACTORY QUALITY AND FITNESS FOR A
//  ||-> PARTICULAR PURPOSE. Please see the CERN-OHL-S v2 for applicable conditions.
//  [*] Source location: https://github.com/Dreamy-source/VN
// 
//  [*] As per CERN-OHL-S v2 section 4, should You produce hardware based on this
//  |-> source, You must where practicable maintain the Source Location visible
//  ||-> on the external case of the product you make using this source.

interface PC_INTF;
    logic clk;
    logic rst;
    logic wr;
    logic en;
    logic stall;
    logic [14:0] cnt;
    logic [14:0] addr;

    modport bus (
        input clk, rst, wr, en, stall, addr,
        output cnt
    );
endinterface

module PC (PC_INTF.bus bus);
    always_ff @(posedge bus.clk) begin
        if (bus.rst)
            bus.cnt <= 0;
        if (bus.wr)
            bus.cnt <= bus.addr;
        if (bus.en && !bus.stall)
            bus.cnt <= bus.cnt + 1;
    end
endmodule
