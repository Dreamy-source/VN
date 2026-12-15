interface MMIO_IF;
    logic Clock;
    logic Write;
    logic [7:0] WriteAddr, ReadAddr;
    logic [4:0] WriteData, ReadData;

    modport Master (
        input Clock,
              Write,
              WriteAddr,
              WriteData,
              ReadAddr,

        output ReadData
    );
endinterface


module MMIO (
    MMIO_IF.Master Self
);
    logic [4:0] Mmio [0:255];
    // address map:
    //  0: Zero Page
    //  1: SSMU IMode State
    //  2: SSMU IMode Status
    //  3: SSMU Rollback State
    //  4: SSMU Rollback Status
    //  5: IMU Error code


    assign Self.ReadData = Mmio[Self.ReadAddr];

    always_ff @(posedge Self.Clock) begin
        if (Self.Write && Self.WriteAddr != 0) begin
            Mmio[Self.WriteAddr] <= Self.WriteData;
        end
    end
endmodule
