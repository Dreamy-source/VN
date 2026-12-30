interface TIMER_INTF;
	logic clk;
	logic rst;
	logic en;
	logic irq;
	logic zv;  // Zero Value (#ZV)

	logic [31:0] cnt;
	logic [31:0] target;

	modport bus (
		input clk, rst, en, target,
		output cnt, irq, zv
	);
endinterface

module TIMER (TIMER_INTF.bus bus);
	always_ff @(posedge bus.clk or posedge bus.rst) begin
		if (bus.rst) begin
			bus.irq <= 0;
			bus.cnt <= 0;
			bus.zv <= 0;
		end
		else if (bus.en) begin
			if (bus.target == 0) begin
				bus.zv <= 1;
				bus.irq <= 0;
				bus.cnt <= 0;
			end
			else begin
				if (bus.cnt >= bus.target) begin
					bus.irq <= 1;
					bus.cnt <= 0;
					bus.zv <= 0;
				end else begin
					bus.cnt <= bus.cnt + 1;
					bus.irq <= 0;
					bus.zv <= 0;
				end
			end
		end else begin
			bus.irq <= 0;
			bus.cnt <= 0;
			bus.zv <= 0;
		end
	end
endmodule

