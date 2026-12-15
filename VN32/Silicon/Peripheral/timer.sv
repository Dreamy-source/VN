interface TIMER_IF;
    logic Clock;
    logic Reset;
    logic CommonEnable;
    logic IMode;
    logic TimerIW;  // IW (Interrupt Controller Wake-up Mode)
    logic TimerIE;  // IE (Interrupt End)
    logic TimerIC;  // IC (Interrupt Continue)

    logic [63:0] AdvancedTicks, CommonTicks;
    logic [63:0] AdvancedTarget;

    modport Master (
        input  Clock,
               Reset,
               CommonEnable,
               IMode,
               AdvancedTarget,
               TimerIW,
               TimerIC,

        output CommonTicks,
               AdvancedTicks,
               TimerIE
    );
endinterface

module TIMER (
    TIMER_IF.Master Self
);
    always_ff @(posedge Self.Clock) begin
        if (Self.Reset) begin
            Self.CommonTicks <= 0;
            Self.AdvancedTicks <= 0;
            
            Self.TimerIE <= 0;
        end else begin
            if (Self.CommonEnable) begin
                Self.CommonTicks <= Self.CommonTicks + 1;
            end

            if (Self.IMode) begin
                Self.TimerIE <= 0;
            end

            // IM (Interrupts Mode)
            if (Self.IMode && Self.TimerIW && Self.TimerIC) begin
                if (Self.AdvancedTicks >= Self.AdvancedTarget) begin
                    Self.TimerIE <= 1;
                    Self.AdvancedTicks <= 0;
                end else begin
                    Self.AdvancedTicks <= Self.AdvancedTicks + 1;
                end
            end else begin
                // NIM (No Interrupts Mode)
                if ((!Self.IMode) && !Self.TimerIW && !Self.TimerIC) begin
                    if (Self.AdvancedTicks >= Self.AdvancedTarget) begin
                        Self.TimerIE <= 1;
                        Self.AdvancedTicks <= 0;
                    end else begin
                        Self.AdvancedTicks <= Self.AdvancedTicks + 1;
                    end
                end
            end
        end
    end
endmodule
