interface TOP_IF;
    logic Clock;
    logic Reset;

    localparam FirmwareLoader = "memboot.vnx";

    modport Master (
        input  Clock,
               Reset
    );
endinterface


module TOP (
    TOP_IF.Master Self
);
    ALU_IF   ALU_IF   ();
    RF_IF    RF_IF    ();
    DCD_IF   DCD_IF   ();
    MMU_IF   MMU_IF   ();
    IMU_IF   IMU_IF   ();
    SSMU_IF  SSMU_IF  ();
    TIMER_IF TIMER_IF ();
    MMIO_IF  MMIO_IF  ();
    RAM_IF   RAM_IF   ();
    PC_IF    PC_IF    ();

    ALU   ALU   (ALU_IF.Master);
    RF    RF    (RF_IF.Master);
    DCD   DCD   (DCD_IF.Master);
    MMU   MMU   (MMU_IF.Master);
    IMU   IMU   (IMU_IF.Master);
    SSMU  SSMU  (SSMU_IF.Master);
    TIMER TIMER (TIMER_IF.Master);
    MMIO  MMIO  (MMIO_IF.Master);
    RAM   RAM   (RAM_IF.Master);
    PC    PC    (PC_IF.Master);


    assign ALU_IF.Operation       = DCD_IF.ALU_Operation;
    assign ALU_IF.Num0            = DCD_IF.ALU_Num0;
    assign ALU_IF.Num1            = DCD_IF.ALU_Num1;

    assign RF_IF.Clock            = Self.Clock;
    assign RF_IF.Write            = DCD_IF.RF_Write;
    assign RF_IF.WriteAddr        = DCD_IF.RF_WriteAddr;
    assign RF_IF.WriteData        = DCD_IF.RF_WriteData;
    assign RF_IF.ReadAddr0        = DCD_IF.RF_ReadAddr0;
    assign RF_IF.ReadAddr1        = DCD_IF.RF_ReadAddr1;

    assign DCD_IF.Clock           = Self.Clock;
    assign DCD_IF.RF_ReadData0    = RF_IF.ReadData0;
    assign DCD_IF.RF_ReadData1    = RF_IF.ReadData1;

    assign MMU_IF.Clock           = Self.Clock;
    assign MMU_IF.RollbackStatus  = SSMU_IF.RollbackStatus;

    assign SSMU_IF.Clock          = Self.Clock;
    assign SSMU_IF.IModeStatus    = MMIO.Mmio[1][0];
    assign SSMU_IF.IModeState     = MMIO.Mmio[2][0];
    assign SSMU_IF.RollbackState  = MMIO.Mmio[3][0];
    assign SSMU_IF.RollbackStatus = MMIO.Mmio[4][0];

    assign TIMER_IF.Clock         = Self.Clock;
    assign TIMER_IF.IMode         = SSMU_IF.IModeStatus;

    assign IMU_IF.Clock           = Self.Clock;
    assign IMU_IF.IMode           = SSMU_IF.IModeStatus;
    assign IMU_IF.TimerIW         = TIMER_IF.ControllerIW;
    assign IMU_IF.TimerIC         = TIMER_IF.ControllerIC;
    assign IMU_IF.TimerIE         = TIMER_IF.ControllerIE;
    assign IMU_IF.ErrorCode       = MMIO.Mmio[5][3:0];

    assign MMIO_IF.Clock          = Self.Clock;
    assign MMIO_IF.Write          = DCD_IF.MMIO_Write;
    assign MMIO_IF.WriteAddr      = DCD_IF.MMIO_WriteAddr;
    assign MMIO_IF.WriteData      = DCD_IF.MMIO_WriteData;

    assign RAM_IF.Clock           = Self.Clock;
    assign RAM_IF.Write           = DCD_IF.RAM_Write;
    assign RAM_IF.WriteAddr       = DCD_IF.RAM_WriteAddr;
    assign RAM_IF.WriteData       = DCD_IF.RAM_WriteData;
    assign RAM_IF.ReadAddr        = PC_IF.RamAddr[5:0];

    assign PC_IF.Clock            = Self.Clock;


    initial $readmemh(Self.FirmwareLoader, RAM.Ram);
endmodule
