interface ALU_INTF;
	logic [4:0]  op;
	logic [31:0] a, b;
	logic [31:0] result;
	logic oe;  // #OE (Opcode Error)
	logic dz;  // #DZ (Division Zero)

	modport bus (
		input op, a, b,
		output result, oe, dz
	);
endinterface

module ALU (ALU_INTF.bus bus);
	logic [31:0] mul_a;
	logic [31:0] mul_b;

	logic [32:0] div_rem;
	logic [31:0] div_result;
	logic [31:0] div_a;
	logic [31:0] div_b;
	logic [32:0] div_b_shf;

	always_comb begin
		bus.oe = 0;
		bus.dz = 0;

		unique case (bus.op)
			default: begin
				bus.result = 0;
				bus.oe = 1;
			end
			0: bus.result = bus.a + bus.b;  // add
			1: bus.result = bus.a - bus.b;  // sub
			2: begin  // mul
				mul_a = bus.a;
				mul_b = bus.b;
				bus.result = 0;

				for (logic [4:0] i = 0; i < 32; i++) begin
					if (mul_b[i] == 1)
						bus.result = bus.result + mul_a;
					mul_a = mul_a << 1;
				end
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
