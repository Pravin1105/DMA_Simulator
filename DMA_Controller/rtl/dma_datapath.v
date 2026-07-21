`timescale 1ns/1ps
`timescale 1ns/1ps

module dma_datapath #(
    parameter DATA_WIDTH   = 32,
    parameter ADDR_WIDTH   = 32,
    parameter LENGTH_WIDTH = 32
)(
    //---------------------------------------------------------
    // Clock and Reset
    //---------------------------------------------------------
    input  wire                     clk,
    input  wire                     reset,

    //---------------------------------------------------------
    // Configuration Inputs
    //---------------------------------------------------------
    input  wire [ADDR_WIDTH-1:0]    cfg_src_addr,
    input  wire [ADDR_WIDTH-1:0]    cfg_dst_addr,
    input  wire [LENGTH_WIDTH-1:0]  cfg_length,

    //---------------------------------------------------------
    // Control Inputs (from Controller)
    //---------------------------------------------------------
    input  wire                     load,
    input  wire                     capture_data,
    input  wire                     update,

    //---------------------------------------------------------
    // Memory Interface
    //---------------------------------------------------------
    input  wire [DATA_WIDTH-1:0]    mem_rdata,

    output wire [ADDR_WIDTH-1:0]    read_addr,
    output wire [ADDR_WIDTH-1:0]    write_addr,
    output wire [DATA_WIDTH-1:0]    write_data,

    //---------------------------------------------------------
    // Status Output
    //---------------------------------------------------------
    output reg  [LENGTH_WIDTH-1:0]  remaining_count
);

    //---------------------------------------------------------
    // Internal Registers
    //---------------------------------------------------------
    reg [ADDR_WIDTH-1:0] current_src;
    reg [ADDR_WIDTH-1:0] current_dst;

    reg [DATA_WIDTH-1:0] data_buffer;

    //---------------------------------------------------------
    // Sequential Logic
    //---------------------------------------------------------
    always @(posedge clk) begin

        if(reset) begin

            current_src     <= 0;
            current_dst     <= 0;
            remaining_count <= 0;
            data_buffer     <= 0;

        end
        else begin

            //-------------------------------------------------
            // LOAD Configuration
            //-------------------------------------------------
            if(load) begin

                current_src     <= cfg_src_addr;
                current_dst     <= cfg_dst_addr;
                remaining_count <= cfg_length;

            end

            //-------------------------------------------------
            // Capture Read Data
            //-------------------------------------------------
            if(capture_data) begin

                data_buffer <= mem_rdata;

            end

            //-------------------------------------------------
            // Update Addresses and Counter
            //-------------------------------------------------
            if(update) begin

                current_src <= current_src + 1'b1;
                current_dst <= current_dst + 1'b1;

                if(remaining_count != 0)
                    remaining_count <= remaining_count - 1'b1;

            end

        end

    end

    //---------------------------------------------------------
    // Memory Address Outputs
    //---------------------------------------------------------
    assign read_addr  = current_src;

    assign write_addr = current_dst;

    assign write_data = data_buffer;

    //---------------------------------------------------------
    // Status
    //---------------------------------------------------------
    assign remaining_last = (remaining_count == 1);

endmodule