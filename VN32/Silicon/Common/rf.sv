interface RF_IF;
    logic        Clock;
    logic        Write;
    logic [4:0]  WriteAddr, ReadAddr0, ReadAddr1;
    logic [31:0] WriteData, ReadData0, ReadData1;

    modport Master (
        input Clock,
              Write,
              WriteAddr,
              WriteData,
              ReadAddr0,
              ReadAddr1,

        output ReadData0,
               ReadData1
    );
endinterface


module RF (
    RF_IF.Master Self
);
    logic [31:0] x [0:31];

    assign Self.ReadData0 = x[Self.ReadAddr0];
    assign Self.ReadData1 = x[Self.ReadAddr1];

    always_ff @(posedge Self.Clock) begin
        if (Self.Write && Self.WriteAddr != 0) begin
            x[Self.WriteAddr] <= Self.WriteData;
        end
    end
endmodule
