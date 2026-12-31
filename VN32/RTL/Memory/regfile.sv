// [Register File]
//  This file describes the processor's fast memory called registers.
//  Describe difficulty: 3/10 [★★★]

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

interface REGFILE_INTF;
    logic clk;
    logic wr;
    logic [4:0]  wr_addr;
    logic [31:0] wr_data;

    logic [4:0]  rd_addr0;
    logic [4:0]  rd_addr1;
    logic [31:0] rd_data0;
    logic [31:0] rd_data1;

    modport bus (
        input clk, wr, wr_addr, wr_data, rd_addr0, rd_addr1,
		output rd_data0, rd_data1
	);
endinterface

module REGFILE (REGFILE_INTF.bus bus);
    logic [31:0] r [0:31];

    assign bus.rd_data0 = r[bus.rd_addr0];
    assign bus.rd_data1 = r[bus.rd_addr1];

    always_ff @(posedge bus.clk) begin
        if (bus.wr && bus.wr_addr != 0)
            r[bus.wr_addr] <= bus.wr_data;
    end
endmodule
