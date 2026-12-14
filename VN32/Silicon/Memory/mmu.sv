interface MMU_IF;
    parameter MemorySlots = 12;  // bits
    parameter MemoryDataPerSlot = 32;

    logic RollbackEnabled;

    logic Clock;
    logic Mode;
    logic PageError;
    logic RangeError;

    // Segmentation
    logic Segment;
    logic [MemorySlots-1:0]       SegmentWriteAddr;
    logic [MemoryDataPerSlot-1:0] SegmentWriteData;

    logic [MemorySlots-1:0]       SegmentUserStart, SegmentUserEnd;

    logic [MemorySlots-1:0]       SegmentWriteAddr_Out;
    logic [MemoryDataPerSlot-1:0] SegmentWriteData_Out;

    modport Master (
        input  RollbackEnabled,
               Clock,
               Mode,
               Segment,
               SegmentWriteAddr,
               SegmentWriteData,
               SegmentUserStart,
               SegmentUserEnd,
        
        output PageError,
               RangeError,
               SegmentWriteAddr_Out,
               SegmentWriteData_Out
    );
endinterface


module MMU (
    MMU_IF.Master Self
);
    // Mode 0: Segmentation
    // Mode 1: Paging
    always_ff @(posedge Self.Clock) begin
        case (Self.Mode)
            default: ;
            0: begin
                // Segmentation
                case (Self.Segment)
                    default: begin
                        if (Self.RollbackEnabled) begin
                            Self.SegmentWriteAddr_Out <= 0;
                            Self.SegmentWriteData_Out <= 0;
                        end

                        Self.RangeError <= 1;
                    end
                    0: begin  // Supervisor
                        if (Self.SegmentWriteAddr == 0) begin
                            if (Self.RollbackEnabled) begin
                                Self.SegmentWriteAddr_Out <= 0;
                                Self.SegmentWriteData_Out <= 0;
                            end
                            Self.PageError <= 1;
                        end else begin
                            Self.SegmentWriteAddr_Out <= Self.SegmentWriteAddr;
                            Self.SegmentWriteData_Out <= Self.SegmentWriteData;
                        end
                    end
                    1: begin  // User
                        if (Self.SegmentWriteAddr >= Self.SegmentUserStart && Self.SegmentWriteAddr <= Self.SegmentUserEnd) begin
                            Self.SegmentWriteAddr_Out <= Self.SegmentWriteAddr;
                            Self.SegmentWriteData_Out <= Self.SegmentWriteData;
                        end else begin
                            if (Self.RollbackEnabled) begin
                                Self.SegmentWriteAddr_Out <= 0;
                                Self.SegmentWriteData_Out <= 0;
                            end
                            Self.PageError <= 1;
                        end
                    end
                endcase
            end
            1: begin
                // Paging
            end
        endcase
    end
endmodule
