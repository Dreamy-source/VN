// System and Status Management Unit (SSMU)
interface SSMU_IF;
    logic Clock;
    logic       Write;
    logic [8:0] WriteOffset;

    logic RangeError;

    // functions
    //  rollback
    logic RollbackState;
    logic RollbackStatus;

    //  int mode
    //      0: No Interrupts Mode (NIM)
    //      1: Interrupts Mode (IM)
    logic IModeState;
    logic IModeStatus;

    modport Master (
        input  Clock,
               Write,
               WriteOffset,
               RollbackState,
               IModeState,
        
        output RangeError,
               RollbackStatus,
               IModeStatus
    );
endinterface


module SSMU (
    SSMU_IF.Master Self
);
    always_ff @(posedge Self.Clock) begin
        if (Self.Write) begin
            case (Self.WriteOffset)
                default: begin
                    Self.RangeError <= 1;
                end
                0: Self.RollbackStatus <= Self.RollbackState;  // Rollback
                1: Self.IModeStatus <= Self.IModeState;        // Interrupts
            endcase
        end
    end
endmodule
