interface TIMER_IF;
    logic Clock;
    logic Reset;
    logic CommonEnable;
    logic AdvancedEnable;
    logic TimerInterrupt;

    logic [63:0] CommonTicks, AdvancedTicks;
    logic [63:0] AdvancedTarget;

    modport Master (
        input  Clock,
               Reset,
               CommonEnable,
               AdvancedEnable,
               AdvancedTarget,

        output CommonTicks,
               AdvancedTicks,
               TimerInterrupt
    );
endinterface

module TIMER (
    TIMER_IF.Master Self
);
    always_ff @(posedge Self.Clock) begin
        if (Self.Reset) begin
            Self.CommonTicks <= 0;
            Self.AdvancedTicks <= 0;
            Self.TimerInterrupt <= 0;
        end else begin
            if (Self.CommonEnable) begin
                Self.CommonTicks <= Self.CommonTicks + 1;
            end

            Self.TimerInterrupt <= 0;

            if (Self.AdvancedEnable) begin
                if (Self.AdvancedTicks >= Self.AdvancedTarget) begin
                    Self.TimerInterrupt <= 1;
                    Self.AdvancedTicks <= 0;
                end else begin
                    Self.AdvancedTicks <= Self.AdvancedTicks + 1;
                end
            end
        end
    end
endmodule
