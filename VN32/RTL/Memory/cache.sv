// [Cache]
//  This file describes the processor's fast memory called cache, level 1 (4KB).
//  Describe difficulty: 2/10 [★★]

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

interface CACHE_INTF;
	logic clk;
	logic wr;
	logic [11:0] wr_addr;
	logic [31:0] wr_data;

	logic [11:0] rd_addr;
	logic [31:0] rd_data;

	modport bus (
		input clk, wr, wr_addr, wr_data, rd_addr,
		output rd_data
	);
endinterface

module CACHE (CACHE_INTF.bus bus);
	logic unsigned [31:0] cache [0:4095];

	assign bus.rd_data = cache[bus.rd_addr];

	always_ff @(posedge bus.clk) begin
		if (bus.wr)
			cache[bus.wr_addr] <= bus.wr_data;
	end
endmodule
