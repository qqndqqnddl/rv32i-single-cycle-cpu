`timescale 1ns / 1ps

module data_memory #(
    parameter DEPTH = 256
    )(
    input   logic           clk,
    input   logic           dwe,
    input   logic   [2:0]   itype,
    input   logic   [31:0]  daddr,
    input   logic   [31:0]  dwdata,
    output  logic   [31:0]  drdata
    );

    logic [7:0] data_ram[0:(DEPTH -1)];

    always_ff @(posedge clk) begin
        if(dwe) begin
            case(itype)
                // SB
                3'b000 : begin
                    data_ram[daddr] <= dwdata[7:0];
                end

                // SH
                3'b001 : begin
                    data_ram[daddr+1] <= dwdata[15:8];
                    data_ram[daddr] <= dwdata[7:0];
                end

                // SW
                3'b010 : begin
                    data_ram[daddr+3] <= dwdata[31:24];
                    data_ram[daddr+2] <= dwdata[23:16];
                    data_ram[daddr+1] <= dwdata[15:8];
                    data_ram[daddr] <= dwdata[7:0];
                end
                default : ;

                /*
                // SB
                3'b000 : begin
                    data_ram[daddr[7:2]][daddr[1:0]*8 +: 8] <= dwdata[7:0];
                end

                // SH
                3'b001 : begin
                    data_ram[daddr[7:3]][daddr[1]*16 +: 16] <= dwdata[15:0];
                end

                // SW
                3'b010 : begin
                    data_ram[daddr[7:3]] <= dwdata;
                end
                default : ;
                */
            endcase
        end
    end

    // load
    // assign drdata = data_ram[daddr[7:2]];
    // assign drdata = {data_ram[daddr+3], data_ram[daddr+2],data_ram[daddr+1], data_ram[daddr]};
    always_comb begin
        drdata = 32'd0;
        case(itype)
            3'b000 : begin  // LB
                drdata = {
                    {24{data_ram[daddr][7]}},
                    data_ram[daddr]
                };
            end

            3'b001 : begin  // LH
               drdata =  {
                    {16{data_ram[daddr+1][7]}},
                    data_ram[daddr+1],
                    data_ram[daddr]
               };
            end

            3'b010 : begin  // LW
                drdata = {
                    data_ram[daddr + 3],
                    data_ram[daddr + 2],
                    data_ram[daddr + 1],
                    data_ram[daddr]
                };
            end

            3'b100 : begin  // LBU
                drdata = {
                    24'd0,
                    data_ram[daddr]
                };
            end

            3'b101 : begin  // LHU
                drdata = {
                    16'd0,
                    data_ram[daddr+1],
                    data_ram[daddr]
                };
            end
        endcase
    end
endmodule

// block ram
module data_sram #(
    parameter DEPTH = 256
)(
    input   logic           clk,
    input   logic           dwe,
    input   logic   [2:0]   itype,
    input   logic   [31:0]  daddr,
    input   logic   [31:0]  dwdata,
    output  logic   [31:0]  drdata
);
    logic [7:0] data_ram[0:(DEPTH - 1)];

endmodule
