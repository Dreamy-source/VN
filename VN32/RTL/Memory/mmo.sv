// [Memory-Mapped Output]
//  This file describes the processor's port-data memory 2 called MMO.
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

interface MMO_INTF;
	logic [14:0] rd_addr;
	logic [31:0] rd_data;

	modport bus (
		input rd_addr,
		output rd_data
	);
endinterface

module MMO (MMO_INTF.bus bus);
	logic [31:0] mmo [0:32767];
    assign bus.rd_data = mmo[bus.rd_addr];
endmodule
