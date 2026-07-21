`timescale 1ns/1ps

module dma_top #(
    parameter DATA_WIDTH   = 32,
    parameter ADDR_WIDTH   = 32,
    parameter LENGTH_WIDTH = 32,
    parameter MEM_DEPTH    = 8192
)(
    input wire clk,
    input wire reset,

    //------------------------------------------------------------
    // Register Interface (CPU/Testbench)
    //------------------------------------------------------------
    input wire                  cfg_write,
    input wire                  cfg_read,
    input wire [3:0]            cfg_addr,
    input wire [DATA_WIDTH-1:0] cfg_wdata,

    output wire [DATA_WIDTH-1:0] cfg_rdata
);

    //------------------------------------------------------------
    // Internal Wires
    //------------------------------------------------------------

    // Register File -> Datapath
    wire [ADDR_WIDTH-1:0] src_addr_cfg;
    wire [ADDR_WIDTH-1:0] dst_addr_cfg;
    wire [LENGTH_WIDTH-1:0] length_cfg;
    wire start_request;

    // Controller -> Datapath
    wire load;
    wire capture_data;
    wire update;

    // Controller -> Memory
    wire read_en;
    wire write_en;

    // Controller -> Register File
    wire clear_start;
    wire dma_busy;
    wire dma_done;

    // Datapath -> Memory
    wire [ADDR_WIDTH-1:0] read_addr;
    wire [ADDR_WIDTH-1:0] write_addr;
    wire [DATA_WIDTH-1:0] write_data;

    // Memory -> Datapath
    wire [DATA_WIDTH-1:0] read_data;

    // Datapath -> Controller
    wire [LENGTH_WIDTH-1:0] remaining_count;

    //------------------------------------------------------------
    // Register File
    //------------------------------------------------------------

    dma_registers #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_registers (

        .clk(clk),
        .reset(reset),

        .cfg_write(cfg_write),
        .cfg_read(cfg_read),
        .cfg_addr(cfg_addr),
        .cfg_wdata(cfg_wdata),
        .cfg_rdata(cfg_rdata),

        .dma_busy(dma_busy),
        .dma_done(dma_done),

        .clear_start(clear_start),

        .cfg_src_addr(src_addr_cfg),
        .cfg_dst_addr(dst_addr_cfg),
        .cfg_length(length_cfg),
        .start_request(start_request)
    );

    //------------------------------------------------------------
    // Controller
    //------------------------------------------------------------

    dma_controller #(
        .LENGTH_WIDTH(LENGTH_WIDTH)
    ) u_controller (

        .clk(clk),
        .reset(reset),

        .start_request(start_request),
        .remaining_count(remaining_count),

        .load(load),
        .read_en(read_en),
        .capture_data(capture_data),
        .write_en(write_en),
        .update(update),

        .busy(dma_busy),
        .done(dma_done),

        .clear_start(clear_start)
    );

    //------------------------------------------------------------
    // Datapath
    //------------------------------------------------------------

    dma_datapath #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .LENGTH_WIDTH(LENGTH_WIDTH)
    ) u_datapath (

        .clk(clk),
        .reset(reset),

        .cfg_src_addr(src_addr_cfg),
        .cfg_dst_addr(dst_addr_cfg),
        .cfg_length(length_cfg),

        .load(load),
        .capture_data(capture_data),
        .update(update),

        .mem_rdata(read_data),

        .read_addr(read_addr),
        .write_addr(write_addr),
        .write_data(write_data),

        .remaining_count(remaining_count)
    );

    //------------------------------------------------------------
    // Memory
    //------------------------------------------------------------

    memory_model #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .MEM_DEPTH(MEM_DEPTH)
    ) u_memory (

        .clk(clk),
        .reset(reset),

        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data),

        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data)
    );

endmodule