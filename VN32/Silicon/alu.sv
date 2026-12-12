interface ALU_IF;
    logic [7:0]  Operation;
    logic [31:0] Num0, Num1, Result;
    logic        OpcodeError;

    modport Master (
        input  Operation, Num0, Num1,
        output Result, OpcodeError
    );
endinterface


module ALU (
    ALU_IF.Master Self
);
    always_comb begin
        Self.OpcodeError = 0;

        case (Self.Operation)
            default: begin
                Self.Result = 0;
                Self.OpcodeError = 1;
            end
            0: Self.Result = Self.Num0 + Self.Num1;
            1: Self.Result = Self.Num0 - Self.Num1;
            2: Self.Result = Self.Num0 * Self.Num1;

            4: Self.Result = Self.Num0 & Self.Num1;
            5: Self.Result = Self.Num0 | Self.Num1;
            6: Self.Result = Self.Num0 ^ Self.Num1;
            7: Self.Result = ~Self.Num0;

            8: Self.Result = Self.Num0 << Self.Num1;
            9: Self.Result = Self.Num0 >> Self.Num1;

            10: Self.Result = $unsigned($signed(Self.Num0) + $signed(Self.Num1));
            11: Self.Result = $unsigned($signed(Self.Num0) - $signed(Self.Num1));
            12: Self.Result = $unsigned($signed(Self.Num0) * $signed(Self.Num1));
        endcase
    end
endmodule
