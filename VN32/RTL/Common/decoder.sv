// [Decoder]
//  This file describes the processor's decoding unit, which routes instruction data to other blocks of the processor.
//  Describe difficulty: 7/10 [★★★★★★★]
//  | Reason: many inter-stage (chain) registers & resets, slightly confusing read logic due to 2 memory types (Cache, Register File), easy to accidentally allow multiple-driven ports.
//  | Recommendation: use any SystemVerilog LSP to quickly check decoder code.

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

interface DECODER_INTF;
	parameter [7:0]
		ADD = 0, SUB = 1, MUL = 2, DIV = 3, AND = 4, OR = 5, XOR = 6, NOT = 7,
		SHL = 8, SHR = 9, ADDSG = 10, SUBSG = 11, MULSG = 12, DIVSG = 13,
		MOV = 14, MOVR = 15, MEMWR = 16, MEMRD = 17;

	logic clk;
	logic rst;
	logic comb_oe;
	logic ff_oe;
	logic [31:0] instr;

	// ALU
	logic [4:0]  alu_op;
	logic [31:0] alu_a, alu_b;

	// RF
	logic rf_wr;
    logic [4:0]  rf_wr_addr;
    logic [31:0] rf_wr_data;

    logic [4:0]  rf_rd_addr0;
    logic [4:0]  rf_rd_addr1;
    logic [31:0] rf_rd_data0;
    logic [31:0] rf_rd_data1;

	// CACHE (need RAM)
	logic cache_wr;
	logic [11:0] cache_wr_addr;
	logic [31:0] cache_wr_data;
	
	logic [11:0] cache_rd_addr;
	logic [31:0] cache_rd_data;

	modport bus (
		input
			clk, rst, instr, rf_rd_data0, rf_rd_data1, cache_rd_data,
		output
			comb_oe, ff_oe, alu_op, alu_a, alu_b, rf_wr, rf_wr_addr, rf_wr_data, rf_rd_addr0, rf_rd_addr1,
			cache_wr, cache_wr_addr, cache_wr_data, cache_rd_addr
	);
endinterface

module DECODER (DECODER_INTF.bus bus);
	// Decoder stages:
	//	1. Sort
	//  2. Read
	//  3. Route

	// Sort
	// Inter-stage registers
	logic [7:0]  srt_op;
	logic [4:0]  srt_wr_addr;
	logic [4:0]  srt_rd_addr0;
	logic [4:0]  srt_rd_addr1;
	logic [22:0] srt_imm;

	logic [9:0]  srt_rt;  // route

	always_comb begin
		srt_op = bus.instr[31:24];
		srt_wr_addr = 0;
		srt_rd_addr0 = 0;
		srt_rd_addr1 = 0;
		srt_imm = 0;

		srt_rt = 3;  // "nothing" branch

		unique case (srt_op)
			bus.ADD, bus.SUB, bus.MUL, bus.DIV, bus.AND, bus.OR, bus.XOR,
			bus.SHL, bus.SHR, bus.ADDSG, bus.SUBSG, bus.MULSG, bus.DIVSG: begin
				srt_wr_addr = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
				srt_rd_addr1 = bus.instr[13:9];
			end
			bus.MOVR: begin
				srt_rt = 1;  // REGFILE

				srt_wr_addr = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
			end
			bus.MEMWR, bus.MEMRD: begin
				// !! TEMPORARILY CACHE !!
				srt_rt = 2;  // CACHE (need RAM)

				srt_wr_addr = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
			end
			bus.NOT: begin
				srt_wr_addr = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
			end
			bus.MOV: begin
				// !! max range 16 !!
				srt_rt = 1;

				srt_op = {4'b0, bus.instr[31:28]};
				srt_wr_addr = bus.instr[27:23];
				srt_imm = bus.instr[22:0];
			end
			default: srt_rt = 3;
		endcase
	end

	// Pre-read
	logic [7:0]  prd_op;
	logic [4:0]  prd_wr_addr;
	logic [4:0]  prd_rd_addr0;
	logic [4:0]  prd_rd_addr1;
	logic [22:0] prd_imm;

	logic [9:0]  prd_rt;

	always_ff @(posedge bus.clk) begin
		if (bus.rst) begin
			prd_op <= 0;
			prd_wr_addr <= 0;
			prd_rd_addr0 <= 0;
			prd_rd_addr1 <= 0;
			prd_imm <= 0;
			prd_rt <= 0;
		end else begin
			prd_op <= srt_op;
			prd_wr_addr <= srt_wr_addr;
			prd_rd_addr0 <= srt_rd_addr0;
			prd_rd_addr1 <= srt_rd_addr1;
			prd_imm <= srt_imm;

			prd_rt <= srt_rt;

			unique case (prd_rt)
				0, 1, 2: begin  // ALU, REGFILE, CACHE (need RAM)
					bus.rf_rd_addr0 <= prd_rd_addr0;
				end
			endcase
		end
	end

	// Read
	logic [7:0]  drd_op;
	logic [4:0]  drd_wr_addr;
	logic [4:0]  drd_rd_addr0;
	logic [4:0]  drd_rd_addr1;
	logic [22:0] drd_imm;

	logic [9:0]  drd_rt;

	always_ff @(posedge bus.clk) begin
		if (bus.rst) begin
			drd_op <= 0;
			drd_wr_addr <= 0;
			drd_rd_addr0 <= 0;
			drd_rd_addr1 <= 0;
			drd_imm <= 0;
			drd_rt <= 0;
		end else begin
			drd_op <= prd_op;
			drd_wr_addr <= prd_wr_addr;
			drd_rd_addr0 <= prd_rd_addr0;
			drd_rd_addr1 <= prd_rd_addr1;
			drd_imm <= prd_imm;

			drd_rt <= prd_rt;

			unique case (drd_rt)
				0: begin  // ALU
					bus.rf_rd_addr1 <= drd_rd_addr1;
				end
				2: begin
					bus.cache_rd_addr <= bus.rf_rd_data0[11:0];
				end
			endcase
		end
	end

	// Route
	logic [7:0]  drt_op;
	logic [4:0]  drt_wr_addr;
	logic [4:0]  drt_rd_addr0;
	logic [4:0]  drt_rd_addr1;
	logic [22:0] drt_imm;

	logic [9:0]  drt_rt;
	
	always_ff @(posedge bus.clk) begin
		bus.rf_wr <= 0;
		bus.cache_wr <= 0;
		
		if (bus.rst) begin
			drt_op <= 0;
			drt_wr_addr <= 0;
			drt_rd_addr0 <= 0;
			drt_rd_addr1 <= 0;
			drt_imm <= 0;
			drt_rt <= 0;
		end else begin
			drt_op <= drd_op;
			drt_wr_addr <= drd_wr_addr;
			drt_rd_addr0 <= drd_rd_addr0;
			drt_rd_addr1 <= drd_rd_addr1;
			drt_imm <= drd_imm;

			drt_rt <= drd_rt;

			unique case (drt_rt)
				0: begin  // ALU
					bus.alu_op <= drt_op[4:0];
					bus.alu_a <= bus.rf_rd_data0;
					bus.alu_b <= bus.rf_rd_data1;
				end
				1: begin
					if (drt_op == 14) begin
						bus.rf_wr <= 1;
						bus.rf_wr_addr <= drt_wr_addr;
						bus.rf_wr_data <= {9'b0, drt_imm};						
					end
					if (drt_op == 15) begin
						bus.rf_wr <= 1;
						bus.rf_wr_addr <= drt_wr_addr;
						bus.rf_wr_data <= bus.rf_rd_data0;
					end
				end
				2: begin  // CACHE (need RAM)
					if (drt_op == 16) begin			
						bus.cache_wr <= 1;
						bus.cache_wr_addr <= bus.rf_rd_data0[11:0];
						bus.cache_wr_data <= bus.rf_rd_data1;
					end
					if (drt_op == 17) begin
						bus.rf_wr <= 1;
						bus.rf_wr_addr <= drt_wr_addr;
						bus.rf_wr_data <= bus.cache_rd_data;
					end
				end
				3: ;  // no stage
			endcase
		end
	end
endmodule
