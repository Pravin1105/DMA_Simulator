`timescale 1ns/1ps

module dma_tb;

    //----------------------------------------------------------
    // Parameters
    //----------------------------------------------------------
    parameter DATA_WIDTH   = 32;
    parameter ADDR_WIDTH   = 32;
    parameter LENGTH_WIDTH = 32;
    parameter MEM_DEPTH    = 8192;

    //----------------------------------------------------------
    // Clock and Reset
    //----------------------------------------------------------
    reg clk;
    reg reset;

    //----------------------------------------------------------
    // Register Interface
    //----------------------------------------------------------
    reg                   cfg_write;
    reg                   cfg_read;
    reg [3:0]             cfg_addr;
    reg [DATA_WIDTH-1:0]  cfg_wdata;

    integer i;
    integer errors;

    wire [DATA_WIDTH-1:0] cfg_rdata;

        //----------------------------------------------------------
    // Device Under Test
    //----------------------------------------------------------

    dma_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .LENGTH_WIDTH(LENGTH_WIDTH),
        .MEM_DEPTH(MEM_DEPTH)
    ) dut (

        .clk(clk),
        .reset(reset),

        .cfg_write(cfg_write),
        .cfg_read(cfg_read),
        .cfg_addr(cfg_addr),
        .cfg_wdata(cfg_wdata),

        .cfg_rdata(cfg_rdata)

    );

        //----------------------------------------------------------
    // Clock Generation
    //----------------------------------------------------------

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

        //----------------------------------------------------------
    // Reset
    //----------------------------------------------------------

    initial begin

        reset     = 1'b1;
        cfg_write = 1'b0;
        cfg_read  = 1'b0;
        cfg_addr  = 4'd0;
        cfg_wdata = 32'd0;

        #20;

        reset = 1'b0;

    end

        //----------------------------------------------------------
    // Waveform Dump
    //----------------------------------------------------------

    initial begin
        $dumpfile("dma.vcd");
        $dumpvars(0, dma_tb);
    end

        //----------------------------------------------------------
    // CPU Register Write
    //----------------------------------------------------------

    task write_reg;

        input [3:0] addr;
        input [31:0] data;

        begin

            @(posedge clk);

            cfg_addr  <= addr;
            cfg_wdata <= data;
            cfg_write <= 1'b1;

            @(posedge clk);

            cfg_write <= 1'b0;

        end

    endtask

    //----------------------------------------------------------
// Display Memory Region
//----------------------------------------------------------
    task display_memory;

        input [ADDR_WIDTH-1:0] start_addr;
        input integer length;
        input [127:0] title;

        integer j;

        begin

            $display("\n=================================================");
            $display("%s", title);
            $display("=================================================");
            $display(" Address\tData");
            $display("---------------------------------------");

            for(j = 0; j < length; j = j + 1)
                $display(" %4d\t\t%4d",
                        start_addr + j,
                        dut.u_memory.memory[start_addr + j]);

            $display("=================================================\n");

        end

    endtask

    //----------------------------------------------------------
    // Verify DMA Transfer
    //----------------------------------------------------------
    task verify_transfer;

        input [ADDR_WIDTH-1:0] src;
        input [ADDR_WIDTH-1:0] dst;
        input integer length;

        integer j;
        integer errors;

        begin

            errors = 0;

            $display("\n==============================================================");
            $display("               DMA VERIFICATION REPORT");
            $display("==============================================================");
            $display("SRC_ADDR\tDEST_ADDDR\tSRC\tDEST\tSTATUS");
            $display("--------------------------------------------------------------");

            for(j = 0; j < length; j = j + 1)
            begin

                if(dut.u_memory.memory[src+j] ==
                dut.u_memory.memory[dst+j])

                    $display("%4d\t\t%4d\t\t%4d\t%4d\tPASS",
                        src+j,
                        dst+j,
                        dut.u_memory.memory[src+j],
                        dut.u_memory.memory[dst+j]);

                else
                begin

                    errors = errors + 1;

                    $display("%4d\t\t%4d\t%4d\tFAIL",
                        src+j,
                        dut.u_memory.memory[src+j],
                        dut.u_memory.memory[dst+j]);

                end

            end

            $display("--------------------------------------------------------------");
            $display("Total Errors : %0d", errors);

            if(errors==0)
                $display("DMA TEST PASSED");
            else
                $display("DMA TEST FAILED");

            $display("==============================================================\n");

        end

    endtask

    //----------------------------------------------------------
// End Simulation
//----------------------------------------------------------
initial begin

    // Wait until reset is released
    @(negedge reset);

    // Wait one clock
    @(posedge clk);

    // Configure DMA
    write_reg(4'h4, 100);      // SRC
    write_reg(4'h8, 2200);      // DST
    write_reg(4'hC, 2048);        // LENGTH

    // Start DMA
    write_reg(4'h0, 1);

end

always @(posedge clk) begin
    $display(
        "T=%0t SRC=%0d DST=%0d REM=%0d BUSY=%b DONE=%b",
        $time,
        dut.u_datapath.current_src,
        dut.u_datapath.current_dst,
        dut.u_datapath.remaining_count,
        dut.u_controller.busy,
        dut.u_controller.done
    );
end

initial begin

    @(negedge reset);

    //------------------------------------------------------
    // Initial Memory
    //------------------------------------------------------

    display_memory(100,2048,"SOURCE MEMORY BEFORE DMA");

    display_memory(2200,8,"DESTINATION MEMORY BEFORE DMA");

    //------------------------------------------------------
    // Wait for DMA Completion
    //------------------------------------------------------

    @(posedge dut.u_controller.done);

    //------------------------------------------------------
    // Final Memory
    //------------------------------------------------------

    display_memory(2200,2048,"DESTINATION MEMORY AFTER DMA");

    //------------------------------------------------------
    // Verification
    //------------------------------------------------------

    verify_transfer(100,2200,2048);

    #20;

    $finish;

end

endmodule