(* top *)
module picoShrike(
	(* iopad_external_pin, clkbuf_inhibit *) input clk,
	(* iopad_external_pin *) output clk_en, 
	(* iopad_external_pin *) input rst,
	(* iopad_external_pin *) output led,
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

assign led_en = 'd1;
assign clk_en = 'd1;
assign BRAM0_RATIO = 2'b00;
assign BRAM0_WCLKEN = 1'b0;
assign BRAM0_RCLKEN = 1'b0;

wire [31:0] mem_addr;
wire [31:0] mem_wdata;
wire [ 3:0] mem_wstrb;
reg  [31:0] mem_rdata;
wire mem_valid;
reg mem_ready;

picorv32 core(
  .clk(clk),
  .resetn(!rst),
  .trap(led),

  .mem_valid(mem_valid),
  .mem_ready(mem_ready),
  .mem_addr(mem_addr),
  .mem_wdata(mem_wdata),
  .mem_wstrb(mem_wstrb),
  .mem_rdata(mem_rdata),

  .pcpi_wr(1'b0),
  .pcpi_rd(32'd0),
  .pcpi_wait(1'b0),
  .pcpi_ready(1'b0),
  .irq(32'd0)
);

reg [3:0] state = 'd0;

always @(posedge clk) begin
  if(rst) begin
    state <= 'd0;    
  end else begin
    mem_ready <= 'd0;
    if(mem_valid) begin
      case(state)
        'd0: begin
          if(|mem_wstrb) state <= 'd1;
          else state <= 'd5;
        end

        //WRITING_STATES
        'd1: begin
          BRAM0_DATA_IN    <= mem_wdata[7:0];
          BRAM0_WRITE_ADDR <= mem_addr[8:0];
          BRAM0_WEN        <= 'd0;
          state <= 'd4;
        end
        'd2: begin
          BRAM0_DATA_IN    <= mem_wdata[15:8];
          BRAM0_WRITE_ADDR <= mem_addr[8:0] + 'd1;
          BRAM0_WEN        <= 'd0;
          state <= 'd3;
        end
        'd3: begin
          BRAM0_DATA_IN    <= mem_wdata[23:16];
          BRAM0_WRITE_ADDR <= mem_addr[8:0] + 'd2;
          BRAM0_WEN        <= 'd0;
          state <= 'd4;
        end
        'd4: begin
          BRAM0_DATA_IN    <= mem_wdata[31:24];
          BRAM0_WRITE_ADDR <= mem_addr[8:0] + 'd3;
          BRAM0_WEN        <= 'd0;
          mem_ready        <= 'd1;
          state <= 'd0;
        end

        //READING STATES
        'd5: begin
          BRAM0_WEN        <= 'd0;
          BRAM0_READ_ADDR  <= mem_addr[8:0]; 
          BRAM0_REN        <= 'd0;
          state <= 'd6;
        end
        'd6: begin
          BRAM0_REN        <= 'd0;
          state <= 'd13;
        end
        'd7: begin
          mem_rdata[7:0]       <= BRAM0_DATA_OUT;
          BRAM0_READ_ADDR  <= mem_addr[8:0] + 'd1; 
          BRAM0_REN        <= 'd0;
          state <= 'd8;
        end
        'd8: begin
          BRAM0_REN        <= 'd0;
          state <= 'd9;
        end
        'd9: begin
          mem_rdata[15:8]      <= BRAM0_DATA_OUT;
          BRAM0_READ_ADDR  <= mem_addr[8:0] + 'd2; 
          BRAM0_REN        <= 'd0;
          state <= 'd10;
        end
        'd10: begin
          BRAM0_REN        <= 'd0;
          state <= 'd11;
        end
        'd11: begin
          mem_rdata[23:16]     <= BRAM0_DATA_OUT;
          BRAM0_READ_ADDR  <= mem_addr[8:0] + 'd3; 
          BRAM0_REN        <= 'd0;
          state <= 'd12;
        end
        'd12: begin
          BRAM0_REN        <= 'd0;
          state <= 'd13;
        end
        'd13: begin
          mem_rdata[31:24]     <= BRAM0_DATA_OUT;
          BRAM0_REN        <= 'd0;
          mem_ready <= 'd1;
          state <= 'd0;
        end
      endcase
    end
  end
end

endmodule

