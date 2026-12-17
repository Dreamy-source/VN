interface TIMER_IF;
    logic Clock;
    logic Reset;
    logic Enable;
    logic IMode;
    
    logic ControllerIW;  // IW (Interrupt Controller Wake-up Mode)
    logic ControllerIE;  // IE (Interrupt End)
    logic ControllerIC;  // IC (Interrupt Continue)

    logic [63:0] Ticks;
    logic [63:0] AdvancedTicks, AdvancedTarget;

    modport Master (
        input  Clock,
               Reset,
               IMode,
               Enable,
               ControllerIW,
               ControllerIC,
               AdvancedTarget,

        output Ticks,
               ControllerIE,
               AdvancedTicks
    );
endinterface


module TIMER (
    TIMER_IF.Master Self
);
    always_ff @(posedge Self.Clock) begin
        if (Self.Reset) begin
            Self.Ticks <= 0;
            Self.AdvancedTicks <= 0;
            
            Self.ControllerIE <= 0;
        end else begin
            if (Self.Enable) begin
                Self.Ticks <= Self.Ticks + 1;
            end

            if (Self.IMode) begin
                Self.ControllerIE <= 0;
            end

            // IM (Interrupts Mode)
            if (Self.IMode && Self.ControllerIW && Self.ControllerIC) begin
                if (Self.AdvancedTicks >= Self.AdvancedTarget) begin
                    Self.ControllerIE <= 1;
                    Self.AdvancedTicks <= 0;
                end else begin
                    Self.AdvancedTicks <= Self.AdvancedTicks + 1;
                end
            end else begin
                // NIM (No Interrupts Mode)
                if ((!Self.IMode) && !Self.ControllerIW && !Self.ControllerIC) begin
                    if (Self.AdvancedTicks >= Self.AdvancedTarget) begin
                        Self.AdvancedTicks <= 0;
                    end else begin
                        Self.AdvancedTicks <= Self.AdvancedTicks + 1;
                    end
                end
            end
        end
    end
endmodule
