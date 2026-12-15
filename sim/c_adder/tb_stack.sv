`timescale 1ns/1ps
module tb;
  logic clk=0, rst=1;
  rv32i_top dut(.clk(clk),.rst(rst));
  wire [31:0] pc = dut.instr_addr;
  wire [31:0] instr = dut.instr;
  wire dwe = dut.dwe;
  wire [31:0] ra = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[1];
  wire [31:0] sp = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[2];
  wire [31:0] s0 = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[8];
  wire [31:0] a0 = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[10];
  wire [31:0] a1 = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[11];
  wire [31:0] a4 = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[14];
  wire [31:0] a5 = dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[15];
  wire [31:0] m252 = {dut.U_DATA_MEM.data_ram[255],dut.U_DATA_MEM.data_ram[254],dut.U_DATA_MEM.data_ram[253],dut.U_DATA_MEM.data_ram[252]};
  wire [31:0] m248 = {dut.U_DATA_MEM.data_ram[251],dut.U_DATA_MEM.data_ram[250],dut.U_DATA_MEM.data_ram[249],dut.U_DATA_MEM.data_ram[248]};
  wire [31:0] m236 = {dut.U_DATA_MEM.data_ram[239],dut.U_DATA_MEM.data_ram[238],dut.U_DATA_MEM.data_ram[237],dut.U_DATA_MEM.data_ram[236]};
  wire [31:0] m232 = {dut.U_DATA_MEM.data_ram[235],dut.U_DATA_MEM.data_ram[234],dut.U_DATA_MEM.data_ram[233],dut.U_DATA_MEM.data_ram[232]};
  wire [31:0] m228 = {dut.U_DATA_MEM.data_ram[231],dut.U_DATA_MEM.data_ram[230],dut.U_DATA_MEM.data_ram[229],dut.U_DATA_MEM.data_ram[228]};
  wire [31:0] m220 = {dut.U_DATA_MEM.data_ram[223],dut.U_DATA_MEM.data_ram[222],dut.U_DATA_MEM.data_ram[221],dut.U_DATA_MEM.data_ram[220]};
  wire [31:0] m216 = {dut.U_DATA_MEM.data_ram[219],dut.U_DATA_MEM.data_ram[218],dut.U_DATA_MEM.data_ram[217],dut.U_DATA_MEM.data_ram[216]};
  wire [31:0] m204 = {dut.U_DATA_MEM.data_ram[207],dut.U_DATA_MEM.data_ram[206],dut.U_DATA_MEM.data_ram[205],dut.U_DATA_MEM.data_ram[204]};
  wire [31:0] m200 = {dut.U_DATA_MEM.data_ram[203],dut.U_DATA_MEM.data_ram[202],dut.U_DATA_MEM.data_ram[201],dut.U_DATA_MEM.data_ram[200]};
  always #5 clk=~clk;
  initial begin $dumpfile("w.vcd"); $dumpvars(0,tb); #10 rst=0; #2700 $finish; end
  always @(negedge clk) if(!rst) $display("t=%0t pc=%h ins=%h ra=%0h sp=%0d s0=%0d a0=%0d a1=%0d a4=%0d a5=%h dwe=%b | M252=%0h M248=%0d M236=%0d M232=%0d M228=%h | M220=%0h M216=%0d M204=%0d M200=%0d",
     $time,pc,instr,ra,sp,s0,a0,a1,a4,a5,dwe,m252,m248,m236,m232,m228,m220,m216,m204,m200);
endmodule
