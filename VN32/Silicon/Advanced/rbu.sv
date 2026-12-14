// Rollback Unit
interface RBU_IF;
    logic Clock;
    logic EnableRollback;

    logic RollbackEnabled;
    
    modport Master (
        input Clock,
              EnableRollback,

        output RollbackEnabled
    );
endinterface


module RBU (
    RBU_IF.Master Self
);
    always_ff @(posedge Self.Clock) begin
        if (Self.EnableRollback) begin
            Self.RollbackEnabled <= 1;
        end else begin
            Self.RollbackEnabled <= 0;
        end
    end
endmodule


