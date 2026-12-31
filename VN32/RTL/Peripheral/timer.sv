// [Timer]
//  This file describes the processor's operations on the temporary count register.
//  Describe difficulty: 3/10 [★★★]
//  | Reason: sticky values take more time to describe, but the logic is simple.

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
//  ||-> on the external case of the product you make using this source

interface TIMER_INTF;
	logic clk;
	logic rst;
	logic en;
	logic ict;
	logic eoi;
	logic zv;  // Zero Value (#ZV)

	logic [31:0] cnt;
	logic [31:0] target;

	modport bus (
		input clk, rst, en, ict, target,
		output cnt, eoi, zv
	);
endinterface

module TIMER (TIMER_INTF.bus bus);
	always_ff @(posedge bus.clk or posedge bus.rst) begin
		if (bus.rst) begin
			bus.eoi <= 0;
			bus.cnt <= 0;
			bus.zv <= 0;
		end
		else if (bus.en && bus.ict) begin
			if (bus.target == 0) begin
				bus.zv <= 1;
				bus.eoi <= 0;
				bus.cnt <= 0;
			end
			else begin
				if (bus.cnt >= bus.target) begin
					bus.eoi <= 1;
					bus.cnt <= 0;
					bus.zv <= 0;
				end else begin
					bus.cnt <= bus.cnt + 1;
					bus.eoi <= 0;
					bus.zv <= 0;
				end
			end
		end else begin
			bus.eoi <= 0;
			bus.cnt <= 0;
			bus.zv <= 0;
		end
	end
endmodule

