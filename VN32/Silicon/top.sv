module TOP (
    input  logic Clock,
    input  logic Reset,
    output logic LED
);
    ALU_IF ALU_IF ();
    RF_IF  RF_IF  ();
    DCD_IF DCD_IF ();
    MMU_IF MMU_IF ();
    RBU_IF RBU_IF ();

    ALU ALU (ALU_IF.Master);
    RF  RF  (RF_IF.Master);
    DCD DCD (DCD_IF.Master);
    MMU MMU (MMU_IF.Master);
    RBU RBU (RBU_IF.Master);


    assign ALU_IF.Operation = DCD_IF.ALU_Operation;
    assign ALU_IF.Num0      = DCD_IF.ALU_Num0;
    assign ALU_IF.Num1      = DCD_IF.ALU_Num1;

    assign RF_IF.Clock     = Clock;
    assign RF_IF.Write     = DCD_IF.RF_Write;
    assign RF_IF.WriteAddr = DCD_IF.RF_WriteAddr;
    assign RF_IF.WriteData = DCD_IF.RF_WriteData;
    assign RF_IF.ReadAddr0 = DCD_IF.RF_ReadAddr0;
    assign RF_IF.ReadAddr1 = DCD_IF.RF_ReadAddr1;

    assign DCD_IF.Clock        = Clock;
    assign DCD_IF.RF_ReadData0 = RF_IF.ReadData0;
    assign DCD_IF.RF_ReadData1 = RF_IF.ReadData1;

    assign MMU_IF.Clock           = Clock;
    assign MMU_IF.RollbackEnabled = RBU_IF.RollbackEnabled;

    assign RBU_IF.Clock = Clock;
endmodule
