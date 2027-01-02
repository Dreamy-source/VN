// [Instruction Memory]
//  This file describes the processor's instruction memory.
//  Describe difficulty: 1/10 [★]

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

interface IMEM_INTF;
    parameter loader = "/home/dreamy/Common/Projects/VN/VN32/RTL/Memory/Loader/program.hex";

    logic [14:0] rd_addr;
    logic [31:0] rd_data;

    modport bus (
        input rd_addr,
        output rd_data
    );
endinterface

module IMEM (IMEM_INTF.bus bus);
    logic [31:0] imem [0:32767];
    initial $readmemh(bus.loader, imem);
    assign bus.rd_data = imem[bus.rd_addr];    
endmodule
