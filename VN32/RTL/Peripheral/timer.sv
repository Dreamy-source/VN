`include "../flags.sv"

interface TIMER_INTF;
	logic clk;
	logic rst;
	logic en;
	logic irq;

	logic [31:0] cnt;
	logic [31:0] target;

	modport bus (
		input clk, rst, en, target,
		output cnt, irq
	);
endinterface

module TIMER (TIMER_INTF.bus bus);
	always_ff @(posedge bus.clk) begin
		if (bus.rst) begin
			bus.irq <= 0;
			bus.cnt <= 0;
		end
		else if (bus.en) begin
			if (bus.cnt >= bus.target) begin
				bus.irq <= 1;
				bus.cnt <= 0;
			end else begin
				bus.cnt <= bus.cnt + 1;
				bus.irq <= 0;
			end
		end else begin
			bus.irq <= 0;
			bus.cnt <= 0;
		end
	end
endmodule

