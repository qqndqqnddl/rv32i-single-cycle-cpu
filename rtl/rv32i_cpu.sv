`timescale 1ns / 1ps

module rv32i_cpu
    import rv32i_pkg::*;
(
    input   logic           clk,
    input   logic           rst,
    // instruction
    input           [31:0]  instr,
    output  logic   [31:0]  instr_addr,
    // data memory
    input   logic   [31:0]  drdata,
    output  logic           dwe,
    output  logic   [2:0]   itype,
    output  logic   [31:0]  daddr,
    output  logic   [31:0]  dwdata
    );

    logic rf_we;
    logic branch;
    logic jal;              // 추가
    logic jalr;             // 추가
    logic [3:0] alu_control;
    logic alusrc;
    logic [2:0] wbsrc;      // 수정

    rv32i_control_unit U_RV32I_CNTRL_UNIT(
        .opcode     (instr[6:0]),
        .funct3     (instr[14:12]),
        .funct7     (instr[31:25]),
        .*
        // .rf_we      (),      // register file write enable
        // .alu_control() // alu control
    );

    rv32i_datapath U_RV32I_DATAPATH(
        .clk        (clk),
        .rst        (rst),
        .instr      (instr),
        .pc         (instr_addr),
        .*
        // .rf_we      (),
        // .alu_control(),
    );

endmodule