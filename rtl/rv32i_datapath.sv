`timescale 1ns / 1ps

import rv32i_pkg::*;

module rv32i_datapath
(
    input   logic           clk,
    input   logic           rst,
    input   logic   [31:0]  instr,
    input   logic           rf_we,          // from control unit
    input   logic           branch,         // ", B type instr
    input   logic           jal,
    input   logic           jalr,
    input   logic           alusrc,         // "
    input   logic   [3:0]   alu_control,    // "
    input   logic   [2:0]   wbsrc,          // "
    input   logic   [31:0]  drdata,         // from data memory
    output  logic   [31:0]  daddr,          // to data memory
    output  logic   [31:0]  dwdata,         // to data memory
    output  logic   [31:0]  pc
);

    logic [31:0] RD1, RD2;
    logic [31:0] alu_result, imm_ext, alusrc_mux, wb_mux;
    logic [31:0] pc_plus_imm, pc_plus_4;
    logic b_taken;
    
    rtype_e rtype_dbg;
    assign rtype_dbg = rtype_e'(alu_control);

    // datapath to data memory
    assign daddr = alu_result;
    assign dwdata = RD2;

    register_file   U_REG_FILE(
        .clk    (clk),
        .rst    (rst),
        .rf_we  (rf_we),        // Register file write enable
        .RA1    (instr[19:15]), // Register Source1 Address : RS1
        .RA2    (instr[24:20]), // Register Source2 Address : RS2
        .WA     (instr[11:7]),  // Regsiter Destination Address : RD
        .WD     (wb_mux),   // write back data from alu
        .RD1    (RD1),    // output RS1 data
        .RD2    (RD2)     // output RS2 data
    );

    imm_extends U_IMM_EXT(
        .instr  (instr), 
        .imm_ext(imm_ext)
    );

    mux_2x1 U_MUX_2X1(
        .sel    (alusrc),
        .in0    (RD2),
        .in1    (imm_ext), 
        .mux_out(alusrc_mux)
    );

    alu U_ALU(
        .in1        (RD1),
        .in2        (alusrc_mux),
        .alu_control(alu_control),
        .b_taken    (b_taken),
        .alu_result (alu_result)
    );

    mux_wb U_MUX_WB(
        .sel    (wbsrc),
        .in0    (alu_result),
        .in1    (drdata),
        .in2    (imm_ext),
        .in3    (pc_plus_imm),
        .in4    (pc_plus_4),
        .mux_out(wb_mux)
    );

    program_counter U_PC(
        .clk        (clk),
        .rst        (rst),
        .b_taken    (b_taken),    // compare result from ALU
        .branch     (branch),     // B-type from control unit
        .jal        (jal),
        .jalr       (jalr),
        .imm_ext    (imm_ext),    // from imm_ext
        .rd1        (RD1),
        .pc_plus_4  (pc_plus_4),
        .pc_plus_imm(pc_plus_imm),
        .pc         (pc)
    );

endmodule

// module register_file(
//     input   logic           clk,
//     input   logic           rst,
//     input   logic           rf_we,  // Register file write enable
// 
//     input   logic   [4:0]   RA1,    // Register Source1 Address : RS1
//     input   logic   [4:0]   RA2,    // Register Source2 Address : RS2
//     input   logic   [4:0]   WA,     // Regsiter Destination Address : RD
//     input   logic   [31:0]  WD,
// 
//     output  logic   [31:0]  RD1,    // output RS1 data
//     output  logic   [31:0]  RD2     // output RS2 data
// );
// 
//     logic [31:0] register_file [0:31];
//     
//     // to initial for testbench
//     // init register x1~x31 : write 1~31
//     integer i;
// 
//     `ifdef SIM_DEBUG
//         `ifdef VIVADO
//             initial begin
//                 for (i = 0; i < 31 ; i = i+1) begin
//                     register_file [i] = i;
// 
//                 end
//             end
//         `endif
//     `endif
//     
//     always_ff @(posedge clk) begin
//         `ifdef SIM_DEBUG
//             `ifdef VCS
//                 if(rst) begin
//                     for (int i = 1; i<32; i++)
//                         register_file[i] <= i;
//                 end
//                 else
//             `endif
//         `endif
//         if (rf_we) begin
//             if(WA != 0)
//                 register_file[WA] <= WD;    // RD
//         end
//     end
// 
//     // output combinational
//     assign RD1 = (RA1 == 0) ? 32'd0:register_file[RA1];    // RS1
//     assign RD2 = (RA2 == 0) ? 32'd0:register_file[RA2];    // RS2
// 
// endmodule

module register_file(
    input   logic           clk,
    input   logic           rst,
    input   logic           rf_we,

    input   logic   [4:0]   RA1,
    input   logic   [4:0]   RA2,
    input   logic   [4:0]   WA,
    input   logic   [31:0]  WD,

    output  logic   [31:0]  RD1,
    output  logic   [31:0]  RD2
);

    logic [31:0] register_file [0:31];

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < 32; i++) begin
            `ifdef SIM_DEBUG
                register_file[i] <= i;        // 디버그: x_i = i (x0는 읽을 때 항상 0)
            `else
                register_file[i] <= 32'd0;    // 일반: 0으로 리셋
            `endif
            end
        end
        else if (rf_we && (WA != 0)) begin
            register_file[WA] <= WD;
        end
    end

    assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];

endmodule

module alu(
    input   logic   [31:0]  in1,
    input   logic   [31:0]  in2,
    input   logic   [3:0]   alu_control,

    output  logic           b_taken, 
    output  logic   [31:0]  alu_result
);
    always_comb begin
        alu_result = 32'd0;
        case(alu_control)
            // funct7[5], funct3
            // 1bit, 3bit

            // ADD
            ADD : begin    
                alu_result = in1 + in2;
            end

            // SUB
            SUB : begin    
                alu_result = in1 - in2;
            end

            // XOR
            XOR : begin    
                alu_result = in1 ^ in2;
            end

            // OR
            OR : begin    
                alu_result = in1 | in2;
            end

            // AND
            AND : begin    
                alu_result = in1 & in2;
            end

            // Shift Left Logical
            SLL : begin
                alu_result = in1 << in2[4:0];
            end

            // Shift Right Logical
            SRL : begin
                alu_result = in1 >> in2[4:0];
            end

            // Shift Right Arith
            SRA : begin
                alu_result = $signed(in1) >>> in2[4:0];
            end

            // Set Less Than (signed)
            SLT : begin
                alu_result = ($signed(in1) < $signed(in2)) ? 32'd1 : 32'd0;
            end

            // Set Less Than U (unsigned)
            SLTU : begin
                alu_result = (in1 < in2) ? 32'd1 : 32'd0;
            end
        endcase        
    end

    always_comb begin
        b_taken = 1'b0; // 1 : ture, 0 : false
        case(alu_control[2:0])  // reference funct3
            BEQ : begin // equal
                if(in1 == in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end

            BNE : begin // not equal
                if(in1 != in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end

            BLT : begin // signed compare
                if($signed(in1) < $signed(in2)) b_taken = 1'b1;
                else b_taken = 1'b0;
            end

            BLTU : begin    // unsigned compare
                if(in1 < in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end

            BGE : begin     // great equal, signed compare
                if($signed(in1) >= $signed(in2)) b_taken = 1'b1;
                else b_taken = 1'b0;
            end

            BGEU : begin    // great equal, unsigned compare
                if(in1 >= in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end
        endcase
    end
endmodule

module imm_extends(
    input   logic   [31:0]  instr, 
    output  logic   [31:0]  imm_ext
);

    always_comb begin
        imm_ext = 32'd0;
        case(instr[6:0])
            OP_STYPE : begin
                imm_ext = {
                    {20{instr[31]}}, 
                    instr[31:25], 
                    instr[11:7]
                };
            end

            OP_ILTYPE, OP_ITYPE, OP_JLTYPE : begin
                imm_ext = {
                    {20{instr[31]}}, 
                    instr[31:20]
                };
            end

            OP_BTYPE : begin
                imm_ext = {
                    {19{instr[31]}},
                    instr[31],
                    instr[7],
                    instr[30:25],
                    instr[11:8],
                    1'b0
                };
            end

            OP_LUTYPE, OP_LATYPE : begin
                imm_ext = {
                    instr[31:12],
                    12'b0
                };
            end

            OP_JTYPE : begin
                imm_ext = {
                    {11{instr[31]}},
                    instr[31],
                    instr[19:12],
                    instr[20],
                    instr[30:21],
                    1'b0
                };
            end

            default : imm_ext = 32'd0;
        endcase
    end
endmodule

module mux_2x1(
    input   logic           sel,
    input   logic   [31:0]  in0,
    input   logic   [31:0]  in1, 
    output  logic   [31:0]  mux_out
);

    assign mux_out = (sel) ? in1 : in0;
endmodule

module mux_wb(
    input   logic   [2:0]   sel,

    input   logic   [31:0]  in0,
    input   logic   [31:0]  in1,
    input   logic   [31:0]  in2,
    input   logic   [31:0]  in3,
    input   logic   [31:0]  in4,

    output  logic   [31:0]  mux_out
);

    always_comb begin
        mux_out = 32'd0;
        case(sel)
            3'b000 : mux_out = in0;
            3'b001 : mux_out = in1;
            3'b010 : mux_out = in2;
            3'b011 : mux_out = in3;
            3'b100 : mux_out = in4;

            default : mux_out = 32'd0;
        endcase
    end
endmodule

// program counter logic
module program_counter(
    input   logic           clk,
    input   logic           rst,

    input   logic           b_taken,    // compare result from ALU
    input   logic           branch,     // B-type from control unit
    input   logic           jal,
    input   logic           jalr,

    input   logic   [31:0]  imm_ext,    // from imm_ext
    input   logic   [31:0]  rd1,

    output  logic   [31:0]  pc, 
    output  logic   [31:0]  pc_plus_4,
    output  logic   [31:0]  pc_plus_imm
);

    logic [31:0] pc_next;
    logic [31:0] pc_base;
    logic [31:0] pc_target;

    logic pc_sel;

    pc_alu  U_PC_PLUS_4(
        .in1        (pc),
        .in2        (32'd4),
        .pc_result  (pc_plus_4)
    );

    mux_2x1 U_PC_BASE_MUX(
        .sel    (jalr),
        .in0    (pc),
        .in1    (rd1),
        .mux_out(pc_base)
    );

    pc_alu  U_PC_PLUS_IMM(
        .in1        (pc_base),
        .in2        (imm_ext),
        .pc_result  (pc_plus_imm)
    );

    assign pc_target = jalr ? {pc_plus_imm[31:1], 1'b0} : pc_plus_imm;
    assign pc_sel = (branch & b_taken) | jal | jalr;

    mux_2x1 U_PC_ALUSRC_MUX(
        .sel    (pc_sel),
        .in0    (pc_plus_4),
        .in1    (pc_target),
        .mux_out(pc_next)
    );

    register_pc U_PC(
        .clk    (clk),
        .rst    (rst),
        .pc_d   (pc_next),   // next PC
        .pc_q   (pc)    // current PC
    );

endmodule

module register_pc(
    input   logic           clk,
    input   logic           rst,
    input   logic   [31:0]  pc_d,   // next PC
    output  logic   [31:0]  pc_q    // current PC
);
    always_ff @(posedge clk, posedge rst) begin
        if(rst)
            pc_q <= 0;
        else 
            pc_q <= pc_d;
    end
endmodule

module pc_alu(
    input   logic   [31:0]  in1,
    input   logic   [31:0]  in2,
    output  logic   [31:0]  pc_result
);
    assign pc_result = in1 + in2;
endmodule