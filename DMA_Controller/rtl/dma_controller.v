`timescale 1ns/1ps

module dma_controller #(
    parameter LENGTH_WIDTH = 32
)(
    input  wire                      clk,
    input  wire                      reset,

    //----------------------------------------------------------
    // Inputs
    //----------------------------------------------------------
    input  wire                      start_request,
    input  wire [LENGTH_WIDTH-1:0]   remaining_count,

    //----------------------------------------------------------
    // Control Outputs
    //----------------------------------------------------------
    output reg                       load,
    output reg                       read_en,
    output reg                       capture_data,
    output reg                       write_en,
    output reg                       update,

    //----------------------------------------------------------
    // Status Outputs
    //----------------------------------------------------------
    output reg                       busy,
    output reg                       done,

    //----------------------------------------------------------
    // Register File Control
    //----------------------------------------------------------
    output reg                       clear_start
);

    //----------------------------------------------------------
    // State Encoding
    //----------------------------------------------------------
    localparam IDLE    = 3'd0;
    localparam LOAD    = 3'd1;
    localparam READ    = 3'd2;
    localparam CAPTURE = 3'd3;
    localparam WRITE   = 3'd4;
    localparam UPDATE  = 3'd5;
    localparam DONE    = 3'd6;

    reg [2:0] state;
    reg [2:0] next_state;

    //----------------------------------------------------------
    // State Register
    //----------------------------------------------------------
    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    //----------------------------------------------------------
    // Next-State Logic
    //----------------------------------------------------------
    always @(*) begin

        next_state = state;

        case(state)

            IDLE: begin
                if(start_request)
                    next_state = LOAD;
            end

            LOAD: begin
                next_state = READ;
            end

            READ: begin
                next_state = CAPTURE;
            end

            CAPTURE: begin
                next_state = WRITE;
            end

            WRITE: begin
                next_state = UPDATE;
            end

            UPDATE: begin
                if(remaining_count == 1)
                    next_state = DONE;
                else
                    next_state = READ;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase

    end

    //----------------------------------------------------------
    // Output Logic (Moore FSM)
    //----------------------------------------------------------
    always @(*) begin

        //------------------------------------------------------
        // Default Values
        //------------------------------------------------------
        load         = 1'b0;
        read_en      = 1'b0;
        capture_data = 1'b0;
        write_en     = 1'b0;
        update       = 1'b0;

        busy         = 1'b0;
        done         = 1'b0;

        clear_start  = 1'b0;

        //------------------------------------------------------
        // State Outputs
        //------------------------------------------------------
        case(state)

            IDLE: begin
                // Idle
            end

            LOAD: begin
                load        = 1'b1;
                busy        = 1'b1;
                clear_start = 1'b1;
            end

            READ: begin
                read_en = 1'b1;
                busy    = 1'b1;
            end

            CAPTURE: begin
                capture_data = 1'b1;
                busy         = 1'b1;
            end

            WRITE: begin
                write_en = 1'b1;
                busy     = 1'b1;
            end

            UPDATE: begin
                update = 1'b1;
                busy   = 1'b1;
            end

            DONE: begin
                done = 1'b1;
            end

        endcase

    end

endmodule