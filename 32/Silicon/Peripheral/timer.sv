interface TIMER_INTF;
	logic clk;
	logic en;
	logic irq;

	logic [31:0] cnt;
	logic [31:0] target;

	modport bus (
		input clk, en, target,
		output cnt, irq
	);
endinterface

module TIMER (TIMER_INTF.bus bus);
	always_ff @(posedge bus.clk) begin
		if (bus.en) begin	
			if (bus.cnt >= bus.target) begin
				bus.irq <= 1;
				bus.cnt <= 0;
			end else bus.cnt <= bus.cnt + 1;
		end
	end
endmodule

