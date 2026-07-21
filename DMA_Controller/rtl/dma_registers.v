`timescale 1ns/1ps

module dma_registers #(
    parameter DATA_WIDTH   = 32,
    parameter ADDR_WIDTH   = 32,
    parameter LENGTH_WIDTH = 32
)(
    //----------------------------------------------------------
    // Clock and Reset
    //----------------------------------------------------------
    input  wire                     clk,
    input  wire                     reset,

    //----------------------------------------------------------
    // CPU Configuration Interface
    //----------------------------------------------------------
    input  wire                     cfg_write,
    input  wire                     cfg_read,

    input  wire [3:0]               cfg_addr,
    input  wire [DATA_WIDTH-1:0]    cfg_wdata,

    output reg  [DATA_WIDTH-1:0]    cfg_rdata,

    //----------------------------------------------------------
    // Controller Status Inputs
    //----------------------------------------------------------
    input  wire                     dma_busy,
    input  wire                     dma_done,
    input  wire                     clear_start,

    //----------------------------------------------------------
    // Outputs to DMA
    //----------------------------------------------------------
    output reg  [ADDR_WIDTH-1:0]    cfg_src_addr,
    output reg  [ADDR_WIDTH-1:0]    cfg_dst_addr,
    output reg  [LENGTH_WIDTH-1:0]  cfg_length,

    output reg                      start_request
);

    //----------------------------------------------------------
    // Register Map
    //----------------------------------------------------------

    localparam REG_CONTROL = 4'h0;
    localparam REG_SRC     = 4'h4;
    localparam REG_DST     = 4'h8;
    localparam REG_LENGTH  = 4'hC;

    //----------------------------------------------------------
    // Write Logic
    //----------------------------------------------------------

    always @(posedge clk) begin

        if(reset) begin

            cfg_src_addr  <= 0;
            cfg_dst_addr  <= 0;
            cfg_length    <= 0;
            start_request <= 1'b0;

        end
        else begin

            //----------------------------------------------
            // Controller clears START after accepting it
            //----------------------------------------------

            if(clear_start)
                start_request <= 1'b0;

            //----------------------------------------------
            // CPU Register Writes
            //----------------------------------------------

            if(cfg_write) begin

                case(cfg_addr)

                    REG_CONTROL:
                        start_request <= cfg_wdata[0];

                    REG_SRC:
                        cfg_src_addr <= cfg_wdata[ADDR_WIDTH-1:0];

                    REG_DST:
                        cfg_dst_addr <= cfg_wdata[ADDR_WIDTH-1:0];

                    REG_LENGTH:
                        cfg_length <= cfg_wdata[LENGTH_WIDTH-1:0];

                    default: ;

                endcase

            end

        end

    end

    //----------------------------------------------------------
    // Read Logic
    //----------------------------------------------------------

    always @(*) begin

        cfg_rdata = 32'd0;

        if(cfg_read) begin

            case(cfg_addr)

                REG_CONTROL:

                    cfg_rdata = {
                        29'd0,
                        dma_done,
                        dma_busy,
                        start_request
                    };

                REG_SRC:

                    cfg_rdata = {
                        {(DATA_WIDTH-ADDR_WIDTH){1'b0}},
                        cfg_src_addr
                    };

                REG_DST:

                    cfg_rdata = {
                        {(DATA_WIDTH-ADDR_WIDTH){1'b0}},
                        cfg_dst_addr
                    };

                REG_LENGTH:

                    cfg_rdata = {
                        {(DATA_WIDTH-LENGTH_WIDTH){1'b0}},
                        cfg_length
                    };

                default:

                    cfg_rdata = 32'd0;

            endcase

        end

    end

endmodule