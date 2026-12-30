interface REGFILE_INTF;
    logic clk;
    logic wr;
    logic [4:0]  wr_addr;
    logic [31:0] wr_data;

    logic [4:0]  rd_addr0;
    logic [4:0]  rd_addr1;
    logic [31:0] rd_data0;
    logic [31:0] rd_data1;

    modport bus (
        input clk, wr, wr_addr, wr_data, rd_addr0, rd_addr1
		output rd_data0, rd_data1
	);
endinterface


module REGFILE (REGFILE_INTF.bus bus);
    logic [31:0] r [0:31];

    assign bus.rd_data0 = r[bus.rd_addr0];
    assign bus.rd_data1 = r[bus.rd_addr1];

    always_ff @(posedge in.clk) begin
        if (in.wr && in.wr_addr != 0)
            r[bus.wr_addr] <= bus.wr_data;
    end
endmodule
