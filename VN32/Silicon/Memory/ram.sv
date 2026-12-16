interface RAM_IF;
    logic Clock;
    logic Write;
    logic [5:0]  WriteAddr, ReadAddr;
    logic [31:0] WriteData, ReadData;

    modport Master (
        input  Clock,
               Write,
               WriteAddr,
               WriteData,
               ReadAddr,
        
        output ReadData
    );
endinterface


module RAM (
    RAM_IF.Master Self
);
    logic [31:0] Ram [0:63];

    assign Self.ReadData = Ram[Self.ReadAddr];

    always_ff @(posedge Self.Clock) begin
        if (Self.Write) begin
            Ram[Self.WriteAddr] <= Self.WriteData;
        end
    end
endmodule
