interface DCD_IF;
    logic        Clock;
    logic        TDRangeError;
    logic        RTRangeError;

    // IMEM
    logic [31:0] IMEM_Instruction;

    // ALU
    logic [7:0]  ALU_Operation;
    logic [31:0] ALU_Num0, ALU_Num1;

    // RF
    logic        RF_Write;
    logic [4:0]  RF_WriteAddr, RF_ReadAddr0, RF_ReadAddr1;
    logic [31:0] RF_WriteData, RF_ReadData0, RF_ReadData1;

    // RAM
    logic        RAM_Write;
    logic [5:0]  RAM_WriteAddr;
    logic [31:0] RAM_WriteData;

    // MMIO
    logic        MMIO_Write;
    logic [7:0]  MMIO_WriteAddr;
    logic [4:0]  MMIO_WriteData;


    modport Master (
        input  Clock,
               IMEM_Instruction,
               RF_ReadData0,
               RF_ReadData1,

        output TDRangeError,
               RTRangeError,

               ALU_Operation,
               ALU_Num0,
               ALU_Num1,

               RF_Write,
               RF_WriteAddr,
               RF_WriteData,
               RF_ReadAddr0,
               RF_ReadAddr1,

               RAM_Write,
               RAM_WriteAddr,
               RAM_WriteData,

               MMIO_Write,
               MMIO_WriteAddr,
               MMIO_WriteData
    );
endinterface


module DCD (
    DCD_IF.Master Self
);
    localparam [7:0] ADD   = 0,  SUB   = 1,  MUL   = 2,  DIV   = 3,
                     AND   = 4,  OR    = 5,  XOR   = 6,  NOT   = 7,
                     SHL   = 8,  SHR   = 9,  ADDSG = 10, SUBSG = 11,
                     MULSG = 12, DIVSG = 13, IMOVE = 14, MOVE  = 15,
                     MEMWR = 16, MEMRD = 17, NONE  = 18;
    

    logic [7:0]  TD_Opcode;
    logic [4:0]  TD_WriteAddress;
    logic [4:0]  TD_ReadAddress0;
    logic [4:0]  TD_ReadAddress1;
    logic [18:0] TD_Immediate;

    logic [8:0]  TD_Route;

    always_comb begin
        Self.TDRangeError = 0;

        TD_Opcode       = Self.IMEM_Instruction[31:24];
        TD_WriteAddress = 0;
        TD_ReadAddress0 = 0;
        TD_ReadAddress1 = 0;
        TD_Immediate    = 0;

        // by default is ALU
        TD_Route = 0;
        
        case (TD_Opcode)
            default: Self.TDRangeError = 1;
            ADD,
            SUB,
            MUL,
            DIV,
            AND,
            OR,
            XOR,
            SHL,
            SHR,
            ADDSG,
            SUBSG,
            MULSG,
            DIVSG: begin
                TD_WriteAddress = Self.IMEM_Instruction[23:19];
                TD_ReadAddress0 = Self.IMEM_Instruction[18:14];
                TD_ReadAddress1 = Self.IMEM_Instruction[13:9];
            end
            NOT: begin
                TD_WriteAddress = Self.IMEM_Instruction[23:19];
                TD_ReadAddress0 = Self.IMEM_Instruction[18:14];
            end
            MOVE: begin
                TD_Route = 1;

                TD_WriteAddress = Self.IMEM_Instruction[23:19];
                TD_ReadAddress0 = Self.IMEM_Instruction[18:14];
            end
            IMOVE: begin
                TD_Route = 1;

                TD_WriteAddress = Self.IMEM_Instruction[23:19];
                TD_Immediate    = Self.IMEM_Instruction[18:0];
            end
            MEMRD,
            MEMWR: begin
                TD_Route = 2;

                TD_WriteAddress = Self.IMEM_Instruction[23:19];
                TD_ReadAddress0 = Self.IMEM_Instruction[18:14];
                TD_ReadAddress1 = Self.IMEM_Instruction[13:9];
            end
            NONE: begin
                // nothing..
            end
        endcase
    end


    logic [7:0]  RT_Opcode;
    logic [4:0]  RT_WriteAddr;
    logic [4:0]  RT_ReadAddress0;
    logic [4:0]  RT_ReadAddress1;
    logic [18:0] RT_Immediate;

    logic [8:0]  RT_Route;

    always_ff @(posedge Self.Clock) begin
        Self.RF_Write   <= 0;
        Self.RAM_Write  <= 0;
        Self.MMIO_Write <= 0;

        RT_Opcode       <= TD_Opcode;
        RT_WriteAddr    <= TD_WriteAddress;
        RT_ReadAddress0 <= TD_ReadAddress0;
        RT_ReadAddress1 <= TD_ReadAddress1;
        RT_Immediate    <= TD_Immediate;

        RT_Route        <= TD_Route;

        case (RT_Route)
            default: Self.RTRangeError <= 1;
            0: begin  // ALU              
                Self.RF_ReadAddr0   <= RT_ReadAddress0;
                Self.RF_ReadAddr1   <= RT_ReadAddress1;

                Self.ALU_Operation  <= RT_Opcode;
                Self.ALU_Num0       <= Self.RF_ReadData0;
                Self.ALU_Num1       <= Self.RF_ReadData1; 
            end
            1: begin  // RF
                Self.RF_Write       <= 1;
                Self.RF_WriteAddr   <= RT_WriteAddr;
                Self.RF_WriteData   <= {13'b0, RT_Immediate};
            end
            2: begin  // RAM
                Self.RF_ReadAddr0   <= RT_ReadAddress0;
                Self.RF_ReadAddr1   <= RT_ReadAddress1;

                Self.RAM_Write      <= 1;
                Self.RAM_WriteAddr  <= Self.RF_ReadData0[5:0];
                Self.RAM_WriteData  <= Self.RF_ReadData1;
            end
            3: begin  // MMIO
                Self.RF_ReadAddr0   <= RT_ReadAddress0;
                Self.RF_ReadAddr1   <= RT_ReadAddress1;

                Self.MMIO_Write     <= 1;
                Self.MMIO_WriteAddr <= Self.RF_ReadData0[7:0];
                Self.MMIO_WriteData <= Self.RF_ReadData1[4:0];
            end
        endcase
    end
endmodule
