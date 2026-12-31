// [Top]
//  This file describes the processor's block interconnect module connections.
//  Describe difficulty: 5/10 [★★★★★]
//  | Reason: easy to get confused in input/output ports (many connections), and easy to run into compile/simulation errors (such as Z/X on ports).
//  | Recommendation: use any SystemVerilog LSP to check port info (example: "input"/"output") quickly.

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

interface TOP_INTF;
	logic clk;

	modport bus (
		input clk
	);
endinterface

module TOP (TOP_INTF.bus bus);
	logic clk;
	assign clk = bus.clk;

	ALU_INTF     alu_if   ();
	DECODER_INTF dcd_if   ();
	REGFILE_INTF rf_if    ();
	MMI_INTF     mmi_if   ();
	MMO_INTF     mmo_if   ();
	IMU_INTF	 imu_if   ();
	TIMER_INTF   tmr_if   ();

	ALU     alu   (alu_if.bus);
	DECODER dcd   (dcd_if.bus);
	REGFILE rf    (rf_if.bus);
	MMI     mmi   (mmi_if.bus);
	MMO     mmo   (mmo_if.bus);
	IMU     imu   (imu_if.bus);
	TIMER   tmr   (tmr_if.bus);

	assign alu_if.op 	  	  	= dcd_if.alu_op;
	assign alu_if.a  	  	  	= dcd_if.alu_a;
	assign alu_if.b  	  	  	= dcd_if.alu_b;

	assign rf_if.clk 	  	  	= clk;
	assign rf_if.wr		  	  	= dcd_if.rf_wr;
	assign rf_if.wr_addr  	  	= dcd_if.rf_wr_addr;
	assign rf_if.wr_data  	  	= dcd_if.rf_wr_data;
	assign rf_if.rd_addr0 	  	= dcd_if.rf_rd_addr0;
	assign rf_if.rd_addr1 	  	= dcd_if.rf_rd_addr1;

	assign mmi_if.clk 	  		= clk;
	assign mmi_if.wr  	  		= dcd_if.mmi_wr;
	assign mmi_if.wr_addr   	= dcd_if.mmi_wr_addr;
	assign mmi_if.wr_data   	= dcd_if.mmi_wr_data;

	assign mmo_if.rd_addr   	= dcd_if.mmo_rd_addr;
	assign mmo_if.rd_data       = dcd_if.mmo_rd_data;
	// MMO for MMRD (Memory-Mapped Read)
	// MMI for MMWR (Memory-Mapped Write)
	assign mmo.mmo[0]	        = tmr_if.cnt;

	assign imu_if.clk    	  	= clk;
	assign imu_if.int_en 	  	= mmi.mmi[0][0:0];

	assign tmr_if.clk 		  	= clk;
	assign tmr_if.en 		  	= mmi.mmi[1][0:0];

	assign dcd_if.clk         	= clk;
	assign dcd_if.rf_rd_data0 	= rf_if.rd_data0;
	assign dcd_if.rf_rd_data1 	= rf_if.rd_data1;
	assign dcd_if.mmo_rd_data  	= mmo_if.rd_data;
endmodule
