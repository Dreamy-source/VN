// Interrupts Management Unit
interface IMU_IF;
    logic Clock;
    logic IMode;
    logic       MaskVectorWrite;
    logic       MaskVectorWriteBit;
    logic [7:0] MaskVectorWriteAddr;

    logic [3:0] ErrorCode;

    logic TimerIW;  // IW (Interrupt Controller Wake-up Mode)
    logic TimerIE;  // IE (Interrupt End)
    logic TimerIC;  // IC (Interrupt Continue)

    modport Master (
        input  Clock,
               IMode,
               MaskVectorWrite,
               MaskVectorWriteAddr,
               MaskVectorWriteBit,
               TimerIE,

        output ErrorCode,
               TimerIC
    );
endinterface


module IMU (
    IMU_IF.Master Self
);
    logic MaskVector [0:255];

    always_ff @(posedge Self.Clock) begin
        if (Self.MaskVectorWrite) begin
            // 0: no mask
            // 1: mask
            MaskVector[Self.MaskVectorWriteAddr] <= Self.MaskVectorWriteBit;
        end

        if ((Self.IMode) && Self.TimerIE && MaskVector[0]) begin
            // Line 0: Timer
            Self.TimerIC <= 1;
        end else begin
            if (!Self.IMode) begin
                // NO_INTERRUPTS_ENABLED
                Self.ErrorCode <= 0;
            end
            if (!Self.TimerIE) begin
                // NO_INTERRUPTS_END_SIGNAL
                Self.ErrorCode <= 1;
            end
            if (!MaskVector[0]) begin
                // NONE_MASKED_INTERRUPT
                Self.ErrorCode <= 2;
            end
        end
    end
endmodule
