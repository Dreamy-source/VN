// [Interrupts Management Unit]
//  This file describes the processor's interrupts management unit, which controlls processor sending & pending interrupts.
//  Describe difficulty: 4/10 [★★★★]
//  | Reason: routing and handshake. 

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
interface IMU_INTF;
    logic clk;
    logic int_en;   // IEN
    logic       wr_offset;
    logic [7:0] avc_wr_addr;
    logic       avc_wr_data;

    logic timer_eoi;  // End Of Interrupt
    logic timer_ict;  // Interrupt Continue

    modport bus (
        input clk, wr_offset, avc_wr_addr, avc_wr_data, timer_eoi, int_en,
        output timer_ict
    );
endinterface

module IMU (IMU_INTF.bus bus);
    // 0: Ignore
    // 1: Active
    logic avc [0:255];  // Active Vector

    always_ff @(posedge bus.clk) begin
        unique case (bus.wr_offset)
            0: begin  // Active Vector (AVC)
                avc[bus.avc_wr_addr] <= bus.avc_wr_data;
            end
        endcase

        if (bus.int_en) begin
            if (avc[0] && bus.timer_eoi) begin
                bus.timer_ict <= 1;
            end
        end
    end
endmodule
