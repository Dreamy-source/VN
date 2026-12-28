interface RAM_INTF;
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

module RAM (RAM_INTF.bus bus);
	logic [31:0] ram [0:4095];

	assign bus.rd_data = ram[bus.rd_addr];

	always_ff @(posedge bus.clk) begin
		if (bus.wr)
			ram[bus.wr_addr] <= bus.wr_data;
	end
endmodule
