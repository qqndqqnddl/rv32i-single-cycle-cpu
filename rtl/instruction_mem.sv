/*
`timescale 1ns / 1ps

module instruction_mem #(
    parameter DEPTH = 256
)(
    input   logic   [31:0]  instr_addr,
    output  logic   [31:0]  instr
);
    logic [31:0] instr_rom [0:DEPTH - 1];

    initial begin
        
        // for testbench stimulus
        // instruction
        // R-type
    
        // X7 = X5 + X6
        // funct7  : rs2   : rs1   : funct3 : rd    : opcode
        // 0000000 : 00110 : 00101 : 000    : 00111 : 0110011
        instr_rom[0] = 32'h006283b3;
    
        // X8 = X5 - X6
        // 0100000 : 00110 : 00101 : 000 : 01000 : 0110011
        instr_rom[1] = 32'h40628433;
    
        // X9 = X2 ^ X8
        // 0000000 : 01000 : 00010 : 100 : 01001 : 0110011
        instr_rom[2] = 32'h008144B3;
    
        // X10 = X1 << X31
        instr_rom[3] = 32'h01f09533;
    
        // X11 = X10 >>> X4
        instr_rom[4] = 32'h404555B3;
    
        // X12 = X4 >>> X2
        instr_rom[5] = 32'h40225633;
    
        // S type
        // M[x3 + 9] = x11, mem addr : 12
        instr_rom[6] = 32'h00b1a4a3;
    
        // IL type LW
        // rd = M[rs1+imm][31:0]
        instr_rom[7] = 32'h0091a603;
    
        // U type LUI
        // lui x14, 0x1234_5;
        instr_rom[8] = 32'h1234_5737;
    
        // U type AUIPC
        // lui x15, 0x2000_1;
        instr_rom[9] = 32'h2000_1797;
    
        // B type BEQ
        // if(x4 == x3) imm = -8;
        instr_rom[10] = 32'hfe320ce3;
    
        // B type BNE
        // if(x4 != x3) imm = -12;
        instr_rom[11] = 32'hfe321ae3;


//        // NOP initialization
//        for (int i=0 ; i<DEPTH ; i++) begin
//            instr_rom[i] = 32'h00000013;
//        end

        // Machine Code Load
        `ifdef SIM_ROM
            $readmemh("./rtl/rv32i_instr.rom", instr_rom);
        `endif

//        // 주소 범위 & 정렬 검사
//        if((instr_addr[1:0] == 2'b00) && (instr_addr[31:2] < DEPTH)) begin
//            instr = instr_rom[instr_addr[31:2]];
//        end
    end

    assign instr = instr_rom[instr_addr[31:2]];

endmodule
*/

`timescale 1ns / 1ps

module instruction_mem #(
    parameter DEPTH = 256
)(
    input   logic   [31:0]  instr_addr,
    output  logic   [31:0]  instr
);
    logic [31:0] instr_rom [0:DEPTH - 1];

    initial begin
        // 빈 공간은 NOP(addi x0, x0, 0)으로 채움
        for (int i = 0; i < DEPTH; i++) instr_rom[i] = 32'h00000013;

`ifdef SIM_ROM
        $readmemh("./rtl/rv32i_instr.rom", instr_rom);
`else
        // ===== 디버그용 하드코딩 테스트 (전제: 리셋 시 x_i = i) =====
        instr_rom[ 0] = 32'h00628533; // [R ] add x10, x5, x6        : x10 = 0x0000000b
        instr_rom[ 1] = 32'h406285b3; // [R ] sub x11, x5, x6        : x11 = 0xffffffff
        instr_rom[ 2] = 32'h00229633; // [R ] sll x12, x5, x2        : x12 = 0x00000014
        instr_rom[ 3] = 32'h0055a6b3; // [R ] slt x13, x11, x5       : x13 = 0x00000001
        instr_rom[ 4] = 32'h0055b733; // [R ] sltu x14, x11, x5      : x14 = 0x00000000
        instr_rom[ 5] = 32'h0062c7b3; // [R ] xor x15, x5, x6        : x15 = 0x00000003
        instr_rom[ 6] = 32'h0045d833; // [R ] srl x16, x11, x4       : x16 = 0x0fffffff
        instr_rom[ 7] = 32'h4045d8b3; // [R ] sra x17, x11, x4       : x17 = 0xffffffff
        instr_rom[ 8] = 32'h0062e933; // [R ] or x18, x5, x6         : x18 = 0x00000007
        instr_rom[ 9] = 32'h0062f9b3; // [R ] and x19, x5, x6        : x19 = 0x00000004
        instr_rom[10] = 32'hffa28a13; // [I ] addi x20, x5, -6       : x20 = 0xffffffff
        instr_rom[11] = 32'h0005aa93; // [I ] slti x21, x11, 0       : x21 = 0x00000001
        instr_rom[12] = 32'hfff2bb13; // [I ] sltiu x22, x5, -1      : x22 = 0x00000001
        instr_rom[13] = 32'h0ff2cb93; // [I ] xori x23, x5, 255      : x23 = 0x000000fa
        instr_rom[14] = 32'h0102ec13; // [I ] ori x24, x5, 16        : x24 = 0x00000015
        instr_rom[15] = 32'h0033fc93; // [I ] andi x25, x7, 3        : x25 = 0x00000003
        instr_rom[16] = 32'h01f09d13; // [I ] slli x26, x1, 31       : x26 = 0x80000000
        instr_rom[17] = 32'h004d5d93; // [I ] srli x27, x26, 4       : x27 = 0x08000000
        instr_rom[18] = 32'h404d5e13; // [I ] srai x28, x26, 4       : x28 = 0xf8000000
        instr_rom[19] = 32'h01c42423; // [S ] sw x28, 8(x8)          : M[16..19] = 0xf8000000
        instr_rom[20] = 32'h01741623; // [S ] sh x23, 12(x8)         : M[20..21] = 0x00fa
        instr_rom[21] = 32'h01740723; // [S ] sb x23, 14(x8)         : M[22..22] = 0xfa
        instr_rom[22] = 32'h00842e83; // [IL] lw x29, 8(x8)          : addr 16 -> x29 = 0xf8000000
        instr_rom[23] = 32'h00a41f03; // [IL] lh x30, 10(x8)         : addr 18 -> x30 = 0xfffff800
        instr_rom[24] = 32'h00a45f83; // [IL] lhu x31, 10(x8)        : addr 18 -> x31 = 0x0000f800
        instr_rom[25] = 32'h00e40483; // [IL] lb x9, 14(x8)          : addr 22 -> x9 = 0xfffffffa
        instr_rom[26] = 32'h00e44183; // [IL] lbu x3, 14(x8)         : addr 22 -> x3 = 0x000000fa
        instr_rom[27] = 32'h123450b7; // [U ] lui x1, 0x12345        : x1 = 0x12345000
        instr_rom[28] = 32'h00001117; // [U ] auipc x2, 0x1          : x2 = 0x00001070
        instr_rom[29] = 32'h00528463; // [B ] beq x5, x5, +8         : taken -> 다음 줄 건너뜀
        instr_rom[30] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[31] = 32'h00629463; // [B ] bne x5, x6, +8         : taken -> 다음 줄 건너뜀
        instr_rom[32] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[33] = 32'h0055c463; // [B ] blt x11, x5, +8        : taken -> 다음 줄 건너뜀
        instr_rom[34] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[35] = 32'h00b2d463; // [B ] bge x5, x11, +8        : taken -> 다음 줄 건너뜀
        instr_rom[36] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[37] = 32'h00b2e463; // [B ] bltu x5, x11, +8       : taken -> 다음 줄 건너뜀
        instr_rom[38] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[39] = 32'h0055f463; // [B ] bgeu x11, x5, +8       : taken -> 다음 줄 건너뜀
        instr_rom[40] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[41] = 32'h00628463; // [B ] beq x5, x6, +8         : not taken -> 다음 줄 실행
        instr_rom[42] = 32'h00138393; // [I ] addi x7, x7, 1         : x7 = 0x00000008
        instr_rom[43] = 32'h0080026f; // [J ] jal x4, +8             : x4 = 0x000000b0
        instr_rom[44] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[45] = 32'h00d20467; // [JL] jalr x8, 13(x4)        : x8 = 0x000000b8
        instr_rom[46] = 32'h06430313; // [I ] addi x6, x6, 100       : (실행되면 안 됨: 분기/점프가 틀리면 x6 = 106이 됨)
        instr_rom[47] = 32'h0ff0000f; // [I ] fence                  : NOP처럼 동작 (레지스터 변화 없음)
        instr_rom[48] = 32'h00000073; // [I ] ecall                  : NOP처럼 동작 (레지스터 변화 없음)
        instr_rom[49] = 32'h00100073; // [I ] ebreak                 : NOP처럼 동작 (레지스터 변화 없음)
        instr_rom[50] = 32'h0000006f; // [J ] jal x0, 0   // end: infinite loop : PC 고정
`endif
    end

    assign instr = instr_rom[instr_addr[$clog2(DEPTH)+1:2]];

endmodule

// ---------------------------------------------------------------
// 실행 후 기대 레지스터 값 (초기값 x_i = i 기준)
// x6 = 6 이면 모든 분기/점프가 올바르게 동작한 것
//   x1  = 0x12345000
//   x2  = 0x00001070
//   x3  = 0x000000fa
//   x4  = 0x000000b0
//   x5  = 0x00000005
//   x6  = 0x00000006
//   x7  = 0x00000008
//   x8  = 0x000000b8
//   x9  = 0xfffffffa
//   x10 = 0x0000000b
//   x11 = 0xffffffff
//   x12 = 0x00000014
//   x13 = 0x00000001
//   x14 = 0x00000000
//   x15 = 0x00000003
//   x16 = 0x0fffffff
//   x17 = 0xffffffff
//   x18 = 0x00000007
//   x19 = 0x00000004
//   x20 = 0xffffffff
//   x21 = 0x00000001
//   x22 = 0x00000001
//   x23 = 0x000000fa
//   x24 = 0x00000015
//   x25 = 0x00000003
//   x26 = 0x80000000
//   x27 = 0x08000000
//   x28 = 0xf8000000
//   x29 = 0xf8000000
//   x30 = 0xfffff800
//   x31 = 0x0000f800
// data memory: M[16..19] = f8000000, M[20..21] = 00fa, M[22] = fa
// ---------------------------------------------------------------
