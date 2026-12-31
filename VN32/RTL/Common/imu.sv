// [Interrupts Management Unit]
//  This file describes the processor's interrupts management unit, which controlls processor sending & pending interrupts.
//  Describe difficulty: ?/10 [★]
//  | Reason: 
//  | Recommendation: 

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
interface IMU_IF;
    logic clk;
    logic       wr_offset;
    logic [7:0] avc_wr_addr;
    logic       avc_wr_data;

    modport bus (
        input clk, wr_offset, avc_wr_addr, avc_wr_data
    );
endinterface

module IMU (IMU_IF.bus bus);
    logic avc [0:255];  // Active Vector

    always_ff @(posedge bus.clk) begin
        unique case (bus.wr_offset)
            0: begin  // Active Vector (AVC)
                avc[bus.avc_wr_addr] <= bus.avc_wr_data;
            end
        endcase
    end
endmodule
