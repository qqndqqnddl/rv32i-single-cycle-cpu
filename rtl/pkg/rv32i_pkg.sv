
package rv32i_pkg;

    `define SIM_DEBUG
    // `define SIM_ROM
    `define VCS

    // Opcode
    typedef enum logic [6:0] {
        OP_RTYPE  = 7'b0110011,
        OP_STYPE  = 7'b0100011,
        OP_BTYPE  = 7'b1100011,
        OP_ILTYPE = 7'b0000011,
        OP_ITYPE  = 7'b0010011,
        OP_LUTYPE = 7'b0110111, // LUI
        OP_LATYPE = 7'b0010111, // AUIPC
        OP_JTYPE  = 7'b1101111, // JAL
        OP_JLTYPE = 7'b1100111  // JALR
    } opcode_e;

    // ALU Operation
    typedef enum logic [3:0] {
        ADD  = 4'b0000,
        SUB  = 4'b1000,
        SLL  = 4'b0001,
        SLT  = 4'b0010,
        SLTU = 4'b0011,
        XOR  = 4'b0100,
        SRL  = 4'b0101,
        SRA  = 4'b1101,
        OR   = 4'b0110,
        AND  = 4'b0111
    } rtype_e;

    // Store
    typedef enum logic [2:0] {
        SB = 3'b000,
        SH = 3'b001,
        SW = 3'b010
    } stype_e;

    // Load
    typedef enum logic [2:0] {
        LB  = 3'b000,
        LH  = 3'b001,
        LW  = 3'b010,
        LBU = 3'b100,
        LHU = 3'b101
    } iltype_e;

    // Branch
    typedef enum logic [2:0] {
        BEQ  = 3'b000,
        BNE  = 3'b001,
        BLT  = 3'b100,
        BGE  = 3'b101,
        BLTU = 3'b110,
        BGEU = 3'b111
    } btype_e;

    // Write Back MUX Select
    typedef enum logic [2:0] {
        WB_ALU = 3'b000,
        WB_MEM = 3'b001,
        WB_IMM = 3'b010,
        WB_AUI = 3'b011,
        WB_PC4 = 3'b100
    } wb_sel_e;

endpackage
