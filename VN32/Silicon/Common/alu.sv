interface ALU_IF;
    logic [7:0]  Operation;
    logic [31:0] Num0, Num1, Result;
    logic        RangeError;
    logic        ArithmeticError;

    modport Master (
        input  Operation,
               Num0,
               Num1,
        
        output Result,
               RangeError,
               ArithmeticError
    );
endinterface


module ALU (
    ALU_IF.Master Self
);
    always_comb begin
        Self.Result = 0;

        Self.RangeError = 0;
        Self.ArithmeticError = 0;

        case (Self.Operation)
            default: begin
                Self.RangeError = 1;
            end
            0: Self.Result = Self.Num0 + Self.Num1;
            1: Self.Result = Self.Num0 - Self.Num1;
            2: Self.Result = Self.Num0 * Self.Num1;
            3: begin
                if (Self.Num1 == 0) begin
                    Self.ArithmeticError = 1;
                end else begin
                    Self.Result = Self.Num0 / Self.Num1;
                end
            end

            4: Self.Result = Self.Num0 & Self.Num1;
            5: Self.Result = Self.Num0 | Self.Num1;
            6: Self.Result = Self.Num0 ^ Self.Num1;
            7: Self.Result = ~Self.Num0;

            8: Self.Result = Self.Num0 << Self.Num1;
            9: Self.Result = Self.Num0 >> Self.Num1;

            10: Self.Result = $unsigned($signed(Self.Num0) + $signed(Self.Num1));
            11: Self.Result = $unsigned($signed(Self.Num0) - $signed(Self.Num1));
            12: Self.Result = $unsigned($signed(Self.Num0) * $signed(Self.Num1));
            13: begin
                if (Self.Num1 == 0) begin
                    Self.ArithmeticError = 1;
                end else begin
                    Self.Result = $unsigned($signed(Self.Num0) / $signed(Self.Num1));
                end
            end
        endcase
    end
endmodule
