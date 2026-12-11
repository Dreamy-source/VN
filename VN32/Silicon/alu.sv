interface ALU_IF;
    logic [7:0]  Operation;
    logic [31:0] nA, nB, Result;
    logic        DivisionZero, OpcodeError;

    modport Master (
        input  Operation, nA, nB,
        output Result, DivisionZero, OpcodeError
    );
endinterface


module ALU (
    ALU_IF.Master Self
);
    always_comb begin
        Self.OpcodeError = 0;
        Self.DivisionZero = 0;

        case (Self.Operation)
            default: begin
                Self.Result = 0;
                Self.OpcodeError = 1;
            end
            0: Self.Result = Self.nA + Self.nB;
            1: Self.Result = Self.nA - Self.nB;
            2: Self.Result = Self.nA * Self.nB;

            4: Self.Result = Self.nA & Self.nB;
            5: Self.Result = Self.nA | Self.nB;
            6: Self.Result = Self.nA ^ Self.nB;
            7: Self.Result = ~Self.nA;

            8: Self.Result = Self.nA << Self.nB;
            9: Self.Result = Self.nA >> Self.nB;
            10: Self.Result = $unsigned($signed(Self.nA) + $signed(Self.nB));
            11: Self.Result = $unsigned($signed(Self.nA) - $signed(Self.nB));
            12: Self.Result = $unsigned($signed(Self.nA) * $signed(Self.nB));
        endcase
    end
endmodule
