interface PC_IF;
    logic Clock;
    logic Reset;
    logic Write;
    logic Start;
    logic [39:0] InsteadAddr;
    logic [39:0] RamAddr;

    modport Master (
        input  Clock,
               Reset,
               Write,
               Start,
               InsteadAddr,

        output RamAddr
    );
endinterface


module PC (
    PC_IF.Master Self
);
    always_ff @(posedge Self.Clock) begin
        if (Self.Reset) begin
            Self.RamAddr <= 0;
        end
        else if (Self.Write) begin
            Self.RamAddr <= Self.InsteadAddr;
        end
        else if (Self.Start) begin
            Self.RamAddr <= Self.RamAddr + 1;
        end
    end
endmodule
