(* top *) module top ( 
    (* iopad_external_pin, clkbuf_inhibit *) input clk,
    (* iopad_external_pin *) output clk_en, 
    (* iopad_external_pin *) input  rst_n, 
    (* iopad_external_pin *) output reg led,
    (* iopad_external_pin *) output led_en,
    
    // BRAM
    (* iopad_external_pin *) output [1:0] BRAM0_RATIO,
    (* iopad_external_pin *) output reg [7:0] BRAM0_DATA_IN,
    (* iopad_external_pin *) output reg      BRAM0_WEN,
    (* iopad_external_pin *) output       BRAM0_WCLKEN,
    (* iopad_external_pin *) output reg [8:0] BRAM0_WRITE_ADDR,
    (* iopad_external_pin *) input  [7:0] BRAM0_DATA_OUT,
    (* iopad_external_pin *) output   reg    BRAM0_REN,
    (* iopad_external_pin *) output       BRAM0_RCLKEN,
    (* iopad_external_pin *) output reg [8:0] BRAM0_READ_ADDR
);

  assign clk_en = 1'b1;
  assign led_en = 'd1;
  assign BRAM0_RATIO = 2'b00;
  assign BRAM0_WCLKEN = 1'b0;
  assign BRAM0_RCLKEN = 1'b0;

  reg [31:0] mem_wdata = 32'hdeadcafe;
  reg [31:0] mem_addr  = 32'h00000000;
  reg [31:0] rdata     = 32'h00000000;

  reg [3:0] state = 'd0;

  always @(posedge clk) begin
    case(state)
      'd0: begin
        BRAM0_DATA_IN    <= mem_wdata[7:0];
        BRAM0_WRITE_ADDR <= 'd0;
        BRAM0_WEN        <= 'd0;
        state <= 'd1;
      end
      'd1: begin
        BRAM0_DATA_IN    <= mem_wdata[15:8];
        BRAM0_WRITE_ADDR <= 'd1;
        BRAM0_WEN        <= 'd0;
        state <= 'd2;
      end
      'd2: begin
        BRAM0_DATA_IN    <= mem_wdata[23:16];
        BRAM0_WRITE_ADDR <='d2;
        BRAM0_WEN        <= 'd0;
        state <= 'd3;
      end
      'd3: begin
        BRAM0_DATA_IN    <= mem_wdata[31:24];
        BRAM0_WRITE_ADDR <= 'd3;
        BRAM0_WEN        <= 'd0;
        state <= 'd4;
      end
      'd4: begin
        BRAM0_WEN        <= 'd0;
        BRAM0_READ_ADDR  <= 'd0; 
        BRAM0_REN        <= 'd0;
        state <= 'd5;
      end
      'd5: begin
        BRAM0_REN        <= 'd0;
        state <= 'd6;
      end
      'd6: begin
        rdata[7:0]       <= BRAM0_DATA_OUT;
        BRAM0_READ_ADDR  <= 'd1; 
        BRAM0_REN        <= 'd0;
        state <= 'd7;
      end
      'd7: begin
        BRAM0_REN        <= 'd0;
        state <= 'd8;
      end
      'd8: begin
        rdata[15:8]      <= BRAM0_DATA_OUT;
        BRAM0_READ_ADDR  <= 'd2; 
        BRAM0_REN        <= 'd0;
        state <= 'd9;
      end
      'd9: begin
        BRAM0_REN        <= 'd0;
        state <= 'd10;
      end
      'd10: begin
        rdata[23:16]     <= BRAM0_DATA_OUT;
        BRAM0_READ_ADDR  <= 'd3; 
        BRAM0_REN        <= 'd0;
        state <= 'd11;
      end
      'd11: begin
        BRAM0_REN        <= 'd0;
        state <= 'd12;
      end
      'd12: begin
        rdata[31:24]     <= BRAM0_DATA_OUT;
        BRAM0_REN        <= 'd0;
        state <= 'd13;
      end
      'd13: begin
        led <= {rdata == mem_wdata};
      end
    endcase
  end
  
endmodule
