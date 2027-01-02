// [Decoder]
//  This file describes the processor's decoding unit, which routes instruction data to other blocks of the processor.
//  Describe difficulty: 7/10 [★★★★★★★]
//  | Reason: many inter-stage (chain) registers & resets, slightly confusing read logic due to 2 memory types (mmio, Register File), easy to accidentally allow multiple-driven ports.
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
		MOV = 14, MOVR = 15, MMWR = 16, MMRD = 17;
		//					 Memory-Mapped

	logic 		 clk;
	logic 		 rst;
	logic 		 comb_oe;
	logic 		 ff_oe;
	logic [31:0] instr;

	// ALU
	logic [4:0]  alu_op;
	logic [31:0] alu_a, alu_b;
	logic [31:0] alu_result;

	// RF
	logic 		 rf_wr;
    logic [4:0]  rf_wr_addr;
    logic [31:0] rf_wr_data;

	logic [4:0]  rf_rd_addr0;
    logic [4:0]  rf_rd_addr1;
    logic [31:0] rf_rd_data0;
    logic [31:0] rf_rd_data1;

    logic [4:0]  rf_alu_rd_addr0;
    logic [4:0]  rf_alu_rd_addr1;
    logic [31:0] rf_alu_rd_data0;
    logic [31:0] rf_alu_rd_data1;

    logic [4:0]  rf_mmi_mmo_rd_addr0;
    logic [4:0]  rf_mmi_mmo_rd_addr1;
    logic [31:0] rf_mmi_mmo_rd_data0;
    logic [31:0] rf_mmi_mmo_rd_data1;
	logic [4:0]  rf_mmi_mmo_rd_addr0_0;
    logic [31:0] rf_mmi_mmo_rd_data0_0;

	// MMI
	logic 		 mmi_wr;
	logic [14:0] mmi_wr_addr;
	logic [31:0] mmi_wr_data;
	// MMO
	logic [14:0] mmo_rd_addr;
	logic [31:0] mmo_rd_data;

	// PC
	logic pc_stall;

	modport bus (
		input
			clk, rst, instr,
			alu_result,
			mmo_rd_data,
			rf_rd_data0, rf_rd_data1,
			rf_alu_rd_data0, rf_alu_rd_data1,
			rf_mmi_mmo_rd_data0, rf_mmi_mmo_rd_data1,
			rf_mmi_mmo_rd_data0_0,
		output
			comb_oe, ff_oe, pc_stall,
			alu_op, alu_a, alu_b,
			rf_wr, rf_wr_addr, rf_wr_data,
			rf_rd_addr0, rf_rd_addr1,
			rf_alu_rd_addr0, rf_alu_rd_addr1,
			rf_mmi_mmo_rd_addr0, rf_mmi_mmo_rd_addr1,
			rf_mmi_mmo_rd_addr0_0,
			mmi_wr, mmi_wr_addr, mmi_wr_data, mmo_rd_addr
	);
endinterface

module DECODER (DECODER_INTF.bus bus);
	// Decoder stages:
	//	1. Sort
	//  2. Component read
	//  3. Read
	//  4. Route

	// Sort
	// Inter-stage registers
	logic [7:0]  srt_op;
	logic [4:0]  srt_wr_addr;
	logic [4:0]  srt_rd_addr0;
	logic [4:0]  srt_rd_addr1;
	logic [18:0] srt_imm;
	logic [9:0]  srt_rt;  // route

	always_comb begin
		srt_op 		 = bus.instr[31:24];
		srt_wr_addr  = 0;
		srt_rd_addr0 = 0;
		srt_rd_addr1 = 0;
		srt_imm      = 0;
		srt_rt 		 = 0;  // "nothing" branch

		case (srt_op)
			bus.ADD, bus.SUB, bus.MUL, bus.DIV, bus.AND, bus.OR, bus.XOR,
			bus.SHL, bus.SHR, bus.ADDSG, bus.SUBSG, bus.MULSG, bus.DIVSG: begin
				srt_rt 		 = 1;  // ALU
				srt_wr_addr  = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
				srt_rd_addr1 = bus.instr[13:9];
			end
			bus.NOT: begin
				srt_rt 		 = 1;
				srt_wr_addr  = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
			end
			bus.MOV: begin
				srt_rt      = 2;  // REGFILE
				srt_wr_addr = bus.instr[23:19];
				srt_imm 	= bus.instr[18:0];
			end
			bus.MOVR: begin
				srt_rt 		 = 2;
				srt_wr_addr  = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
			end
			bus.MMWR, bus.MMRD: begin
				srt_rt       = 3;  // MMI+MMO
				srt_wr_addr  = bus.instr[23:19];
				srt_rd_addr0 = bus.instr[18:14];
			end
			default: ;
		endcase
	end

	// Pre-read
	logic [7:0]  prd_op;
	logic [4:0]  prd_wr_addr;
	logic [4:0]  prd_rd_addr0;
	logic [4:0]  prd_rd_addr1;
	logic [18:0] prd_imm;
	logic [9:0]  prd_rt;

	always_ff @(posedge bus.clk) begin
		if (bus.rst) begin
			prd_op 	     <= 0;
			prd_wr_addr  <= 0;
			prd_rd_addr0 <= 0;
			prd_rd_addr1 <= 0;
			prd_imm 	 <= 0;
			prd_rt 		 <= 0;
		end else begin
			prd_op 	     <= srt_op;
			prd_wr_addr  <= srt_wr_addr;
			prd_rd_addr0 <= srt_rd_addr0;
			prd_rd_addr1 <= srt_rd_addr1;
			prd_imm 	 <= srt_imm;
			prd_rt 		 <= srt_rt;

			case (srt_rt)
				0: ;
				1: ;
				3: begin
					if (srt_op == bus.MMRD)
						bus.rf_mmi_mmo_rd_addr0_0 <= srt_rd_addr0;
				end
				default: ;
			endcase
		end
	end

	// Read
	logic [7:0]  rd_op;
	logic [4:0]  rd_wr_addr;
	logic [4:0]  rd_rd_addr0;
	logic [4:0]  rd_rd_addr1;
	logic [18:0] rd_imm;
	logic [9:0]  rd_rt;

	always_ff @(posedge bus.clk) begin
		if (bus.rst) begin
			rd_op 	    <= 0;
			rd_wr_addr  <= 0;
			rd_rd_addr0 <= 0;
			rd_rd_addr1 <= 0;
			rd_imm 	 	<= 0;
			rd_rt 		<= 0;
		end else begin
			rd_op 	    <= prd_op;
			rd_wr_addr  <= prd_wr_addr;
			rd_rd_addr0 <= prd_rd_addr0;
			rd_rd_addr1 <= prd_rd_addr1;
			rd_imm 	 	<= prd_imm;
			rd_rt 		<= prd_rt;

			case (prd_rt)
				0: ;
				1: begin  // ALU
					bus.rf_alu_rd_addr0 <= prd_rd_addr0;
					bus.rf_alu_rd_addr1 <= prd_rd_addr1;
				end
				2: begin  // REGFILE
					if (prd_op == bus.MOVR)
						bus.rf_rd_addr0 <= prd_rd_addr0;
				end
				3: begin  // MMI+MMO
					case (prd_op)
						bus.MMWR: begin
							bus.rf_mmi_mmo_rd_addr0 <= prd_rd_addr0;
							bus.rf_mmi_mmo_rd_addr1 <= prd_rd_addr1;
						end
						bus.MMRD: begin
							bus.mmo_rd_addr <= bus.rf_mmi_mmo_rd_data0_0[14:0];
						end
						default: ;
					endcase
				end
				default: ;
			endcase
		end
	end

	// Route
	logic [7:0]  rt_op;
	logic [4:0]  rt_wr_addr;
	logic [4:0]  rt_rd_addr0;
	logic [4:0]  rt_rd_addr1;
	logic [18:0] rt_imm;
	logic [9:0]  rt_rt;

	always_ff @(posedge bus.clk) begin
		if (bus.rst) begin
			rt_op 		<= 0;
			rt_wr_addr  <= 0;
			rt_rd_addr0 <= 0;
			rt_rd_addr1 <= 0;
			rt_imm 	 	<= 0;
			rt_rt 		<= 0;
		end else begin
			rt_op 	    <= rd_op;
			rt_wr_addr  <= rd_wr_addr;
			rt_rd_addr0 <= rd_rd_addr0;
			rt_rd_addr1 <= rd_rd_addr1;
			rt_imm 	 	<= rd_imm;
			rt_rt 		<= rd_rt;

			case (rd_rt)
				0: ;
				1: begin  // ALU
					bus.alu_op <= rd_op[4:0];
					bus.alu_a  <= bus.rf_alu_rd_data0;
					bus.alu_b  <= bus.rf_alu_rd_data1;
				end
				default: ;
			endcase
		end
	end

	// .stall
	always_comb begin
		bus.pc_stall = 0;

		if (bus.rf_wr)
			bus.pc_stall = 1;
	end

	// Final route
	logic [7:0]  frt_op;
	logic [4:0]  frt_wr_addr;
	logic [4:0]  frt_rd_addr0;
	logic [4:0]  frt_rd_addr1;
	logic [18:0] frt_imm;
	logic [9:0]  frt_rt;

	always_ff @(posedge bus.clk) begin
		bus.rf_wr  <= 0;
		bus.mmi_wr <= 0;

		if (bus.rst) begin
			frt_op 		 <= 0;
			frt_wr_addr  <= 0;
			frt_rd_addr0 <= 0;
			frt_rd_addr1 <= 0;
			frt_imm 	 <= 0;
			frt_rt 		 <= 0;
		end else begin
			frt_op 	     <= rt_op;
			frt_wr_addr  <= rt_wr_addr;
			frt_rd_addr0 <= rt_rd_addr0;
			frt_rd_addr1 <= rt_rd_addr1;
			frt_imm 	 <= rt_imm;
			frt_rt 		 <= rt_rt;

			case (rt_rt)
				0: ;
				1: begin
					bus.rf_wr      <= 1;
					bus.rf_wr_addr <= rt_wr_addr;
					bus.rf_wr_data <= bus.alu_result;
				end
				2: begin  // REGFILE
					case (rt_op)
						bus.MOV: begin
							bus.rf_wr	   <= 1;
							bus.rf_wr_addr <= rt_wr_addr;
							bus.rf_wr_data <= {13'b0, rt_imm};
						end
						bus.MOVR: begin
							bus.rf_wr      <= 1;
							bus.rf_wr_addr <= rt_wr_addr;
							bus.rf_wr_data <= bus.rf_rd_data0;
						end
						default: ;
					endcase
				end
				3: begin  // MMI+MMO
					case (rt_op)
						bus.MMWR: begin
							bus.mmi_wr	    <= 1;
							bus.mmi_wr_addr <= bus.rf_mmi_mmo_rd_data0[14:0];
							bus.mmi_wr_data <= bus.rf_mmi_mmo_rd_data1;
						end
						bus.MMRD: begin
							bus.rf_wr 	   <= 1;
							bus.rf_wr_addr <= rt_wr_addr;
							bus.rf_wr_data <= bus.mmo_rd_data;
						end
						default: ;
					endcase
				end
				default: ;
			endcase
		end
	end
endmodule
