`timescale 1ns/1ps

module memory_model #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32,
    parameter MEM_DEPTH  = 1024
)(
    input  wire                     clk,
    input  wire                     reset,

    //------------------------------------------------------------
    // Read Port
    //------------------------------------------------------------
    input  wire                     read_en,
    input  wire [ADDR_WIDTH-1:0]    read_addr,
    output reg  [DATA_WIDTH-1:0]    read_data,

    //------------------------------------------------------------
    // Write Port
    //------------------------------------------------------------
    input  wire                     write_en,
    input  wire [ADDR_WIDTH-1:0]    write_addr,
    input  wire [DATA_WIDTH-1:0]    write_data
);

    //------------------------------------------------------------
    // Memory Array
    //------------------------------------------------------------
    reg [DATA_WIDTH-1:0] memory [0:MEM_DEPTH-1];

    integer i;

    //------------------------------------------------------------
    // Memory Initialization
    //------------------------------------------------------------
    initial begin

        // Clear entire memory
        for(i = 0; i < MEM_DEPTH; i = i + 1)
            memory[i] = {DATA_WIDTH{1'b0}};

        // Sample source data
        memory[100] = 32'd11;
        memory[101] = 32'd22;
        memory[102] = 32'd33;
        memory[103] = 32'd44;
        memory[104] = 32'd55;
        memory[105] = 32'd66;
        memory[106] = 32'd77;
        memory[107] = 32'd88;

    end

    //------------------------------------------------------------
    // Synchronous Read / Write
    //------------------------------------------------------------
    always @(posedge clk) begin

        if(reset) begin

            read_data <= {DATA_WIDTH{1'b0}};

        end
        else begin

            //----------------------------------------------------
            // Write Operation
            //----------------------------------------------------
            if(write_en)
                memory[write_addr] <= write_data;

            //----------------------------------------------------
            // Read Operation
            //----------------------------------------------------
            if(read_en)
                read_data <= memory[read_addr];

        end

    end

endmodule