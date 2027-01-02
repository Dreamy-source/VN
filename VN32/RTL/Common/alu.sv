/* verilator lint_off WIDTHTRUNC */
// [Arithmetic Logic Unit]
//  This file describes the processor's arithmetic and logic operations.
//  Describe difficulty: 5/10 [★★★★★]
//  | Reason: multiplication and division formulas are tricky, but the logic is simple.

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

interface ALU_INTF;
	logic [4:0]  op;      // Operation
	logic [31:0] a, b;    // Operands
	logic [31:0] result;
	logic oe;  // #OE (Opcode Error)
	logic dz;  // #DZ (Division Zero)

	modport bus (
		input op, a, b,
		output result, oe, dz
	);
endinterface

module ALU (ALU_INTF.bus bus);
	logic [31:0] acc;

	logic [32:0] div_rem;
	logic [31:0] div_result;
	logic [31:0] div_a;
	logic [31:0] div_b;
	logic [32:0] div_b_shf;

	always_comb begin
		$display("stblk comb logic (we are in ALU!) a=%0d, b=%0d", bus.a, bus.b);
		div_result = 0;
		div_a 	   = 0;
		div_b 	   = 0;
		div_rem    = 0;
		div_b_shf  = 0;
		acc    	   = 0;
		bus.oe 	   = 0;
		bus.dz     = 0;

		case (bus.op)
			default: begin
				bus.result = 0;
				bus.oe = 1;
			end
			0: begin
				$display("internal stblk add op (op ADD) a=%0d, b=%0d", bus.a, bus.b);
				bus.result = bus.a + bus.b;  // add
				$display("internal endblk add op (op ADD) a=%0d, b=%0d, result=%0d", bus.a, bus.b, bus.result);
			end
			1: bus.result = bus.a - bus.b;  // sub
			2: begin  // mul
				acc = 0;
				for (logic [5:0] i = 0; i < 32; i++) begin
					if (bus.b[i] == 1) acc = acc + (bus.a << i);
				end
				bus.result = acc;
			end
			3: begin  // div
				if (bus.b == 0) begin
					bus.result = 0;
					bus.dz = 1;
				end else begin
					div_result = 0;
					div_a = bus.a;
					div_b = bus.b;
					div_rem = {1'b0, div_a};
					div_b_shf = {1'b0, div_b} << 31;

					for (logic signed [5:0] i = 31; i >= 0; i--) begin
						if (div_rem >= div_b_shf) begin
							div_rem = div_rem - div_b_shf;
							div_result[i] = 1;
						end
						div_b_shf = div_b_shf >> 1;
					end
					bus.result = div_result;
				end
			end
			4: bus.result = bus.a & bus.b;		// and
			5: bus.result = bus.a | bus.b;		// or
			6: bus.result = bus.a ^ bus.b;		// xor
			7: bus.result = ~bus.a;				// not
			8: bus.result = bus.a << bus.b[4:0];  // shl
			9: bus.result = bus.a >> bus.b[4:0];  // shr
			10: bus.result = $unsigned($signed(bus.a) + $signed(bus.b));  // addsg
			11: bus.result = $unsigned($signed(bus.a) - $signed(bus.b));  // subsg
		endcase
	end
endmodule
