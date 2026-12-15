`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input   logic   [6:0]   opcode,
    input   logic   [2:0]   funct3,
    input   logic   [6:0]   funct7,
    output  logic           branch,
    output  logic           jal,            // 추가
    output  logic           jalr,           // 추가
    output  logic           rf_we,          // register file write enable
    output  logic           alusrc,         // control to alu source2 mux
    output  logic   [3:0]   alu_control,    // alu control
    output  logic   [2:0]   wbsrc,          // 수정: to wb mux at datapath
    output  logic   [2:0]   itype,          // data memory command for SB, SH, SW, LB, LH, LW, etc
    output  logic           dwe             // data memory write enable
);

`ifdef SIM_DEBUG
    opcode_e    opcode_dbg;
    rtype_e     rtype_dbg;
    stype_e     stype_dbg;
    iltype_e    iltype_dbg;
    btype_e     btype_dbg;

    assign opcode_dbg   = opcode_e'(opcode);
    assign rtype_dbg    = rtype_e'(alu_control);
    assign stype_dbg    = stype_e'(funct3);
    assign iltype_dbg   = iltype_e'(funct3);
    assign btype_dbg    = btype_e'(funct3);
`endif

    always_comb begin
        rf_we       = 1'b0;
        branch      = 1'b0;
        jal         = 1'b0;     // 추가
        jalr        = 1'b0;     // 추가
        alusrc      = 1'b0;
        alu_control = 4'b0_000; // default funct7[5], funct3: ADD
        wbsrc       = 3'b000;   // 수정
        itype       = 3'b000;
        dwe         = 1'b0;

        case(opcode)
            OP_RTYPE : begin // R-type
                rf_we       = 1'b1;
                branch      = 1'b0;
                alusrc      = 1'b0;
                alu_control = {funct7[5], funct3};
                wbsrc       = 3'b000;   // 수정
                itype       = 3'b000;
                dwe         = 1'b0;     // R-type
            end

            OP_STYPE : begin // S-type
                rf_we       = 1'b0;
                branch      = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                wbsrc       = 3'b000;   // 수정
                itype       = funct3;   // SB, SH, SW
                dwe         = 1'b1;     // Store type
            end

            OP_ILTYPE : begin // IL-type
                rf_we       = 1'b1;
                branch      = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                wbsrc       = 3'b001;   // 수정
                itype       = funct3;   // LB, LBU, LH, LHU, LW
                dwe         = 1'b0;     // Load type
            end

            OP_ITYPE : begin // I-type
                rf_we       = 1'b1;
                branch      = 1'b0;
                alusrc      = 1'b1;     // select imm ext

                if(funct3 != 3'b101)
                    alu_control = {1'b0, funct3};
                else
                    alu_control = {funct7[5], funct3}; // SRL, SRA

                wbsrc       = 3'b000;   // 수정
                itype       = funct3;   // i type
                dwe         = 1'b0;     // i type
            end

            OP_BTYPE : begin
                branch      = 1'b1;
                alu_control = {1'b0, funct3};
                wbsrc       = 3'b000;   // 수정
            end

            OP_LUTYPE : begin
                rf_we       = 1'b1;
                wbsrc       = 3'b010;   // 수정
            end

            OP_LATYPE : begin
                rf_we       = 1'b1;
                wbsrc       = 3'b011;   // 수정
            end

            // 추가: JAL
            OP_JTYPE : begin
                rf_we       = 1'b1;
                jal         = 1'b1;
                wbsrc       = 3'b100;
            end

            // 추가: JALR
            OP_JLTYPE : begin
                if(funct3 == 3'b000) begin
                    rf_we   = 1'b1;
                    jalr    = 1'b1;
                    wbsrc   = 3'b100;
                end
            end

            default : begin
                // Maintain default values
            end
        endcase
    end
endmodule