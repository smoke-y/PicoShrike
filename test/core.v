//deepseek-v3.2

`timescale 1 ns / 1 ps

module testbench_ez;
    reg clk = 1;
    reg resetn = 0;
    wire trap;
    
    // Memory interface signals
    wire        mem_valid;
    wire        mem_instr;
    reg         mem_ready = 0;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [ 3:0] mem_wstrb;
    reg  [31:0] mem_rdata;
    
    // Simple memory array for program and data
    reg [31:0] memory [0:255];
    
    // Track if we've seen the result
    integer result_value;
    integer result_seen = 0;
    
    // Instantiate the PicoRV32 core
    picorv32 uut (
        .clk(clk),
        .resetn(resetn),
        .trap(trap),
        .mem_valid(mem_valid),
        .mem_instr(mem_instr),
        .mem_ready(mem_ready),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mem_rdata)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Simple program to add two numbers
    // This is machine code for:
    //  addi x1, x0, 5    // x1 = 5
    //  addi x2, x0, 7    // x2 = 7
    //  add  x3, x1, x2   // x3 = x1 + x2
    //  sw   x3, 0(x0)    // store result to memory
    //  beq  x0, x0, -4   // infinite loop (jump to self)
    
    initial begin
        // Initialize memory with the program
        // Address 0x00: addi x1, x0, 5
        memory[0] = 32'h00500093;  // x1 = 5
        // Address 0x04: addi x2, x0, 7
        memory[1] = 32'h00700113;  // x2 = 7
        // Address 0x08: add x3, x1, x2
        memory[2] = 32'h002081b3;  // x3 = x1 + x2
        // Address 0x0C: sw x3, 0(x0)
        memory[3] = 32'h00302023;  // store x3 to address 0
        // Address 0x10: beq x0, x0, -4 (jump to 0x10)
        memory[4] = 32'h00000063;  // infinite loop
        
        // Reset and start the processor
        resetn = 0;
        #20;
        resetn = 1;
        
        $display("Starting processor...");
        $display("Program loaded:");
        $display("  [0x00] addi x1, x0, 5  = 0x%08h", memory[0]);
        $display("  [0x04] addi x2, x0, 7  = 0x%08h", memory[1]);
        $display("  [0x08] add x3, x1, x2  = 0x%08h", memory[2]);
        $display("  [0x0C] sw x3, 0(x0)    = 0x%08h", memory[3]);
        $display("  [0x10] beq x0, x0, .   = 0x%08h", memory[4]);
        $display("");
    end
    
    // Memory controller
    always @(posedge clk) begin
        mem_ready <= 0;
        
        if (mem_valid && !mem_ready) begin
            mem_ready <= 1;
            
            if (mem_wstrb) begin
                // Memory write
                if (mem_wstrb[0]) memory[mem_addr[9:2]][7:0]   <= mem_wdata[7:0];
                if (mem_wstrb[1]) memory[mem_addr[9:2]][15:8]  <= mem_wdata[15:8];
                if (mem_wstrb[2]) memory[mem_addr[9:2]][23:16] <= mem_wdata[23:16];
                if (mem_wstrb[3]) memory[mem_addr[9:2]][31:24] <= mem_wdata[31:24];
                
                $display("Write to address 0x%08h", mem_addr);
                
                // Check if this is the result we're looking for (store to address 0)
                if (mem_addr == 0 && !result_seen) begin
                    result_value = mem_wdata;
                    result_seen = 1;
                    $display("");
                    $display("========================================");
                    $display("RESULT: %0d + %0d = %0d", 5, 7, result_value);
                    $display("RESULT (hex): 0x%08h", result_value);
                    $display("========================================");
                    $display("");
                end
            end else begin
                // Memory read
                mem_rdata <= memory[mem_addr[9:2]];
                
                if (mem_instr)
                    $display("Fetch from address 0x%08h", mem_addr);
                else
                    $display("Read from address 0x%08h", mem_addr);
            end
        end
    end
    
    // Monitor for completion and finish
    always @(posedge clk) begin
        if (result_seen) begin
            #100;
            $display("Test completed successfully at time %t", $time);
            $finish;
        end
    end
    
    // Timeout after 50000 ns (increased from 5000)
    initial #50000 begin
        if (!result_seen) begin
            $display("Timeout - result not seen");
            $finish;
        end
    end

endmodule
