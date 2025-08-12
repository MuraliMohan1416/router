//+FHDR..................................
//Copyright 2025 - Maven Silicon Softech Pvt Ltd.All Rights Reserved
//Maven Silicon Confidential Proprietary
//.......................................
//FILE NAME     : router_sync.v
//DEPARTMENT    : L&D
//AUTHOR        : maven-silicon
//AUTHOR'S EMAIL: 
//........................................
//RELEASE HISTORY
//VERSION DATE   : 1
//AUTHOR         : 
//DESCRIPTION    : To generate write enable signal and time out signal 
//..............................................
//KEYWORDS : N/A
//..............................................
//PURPOSE  : To generate write enable signal and time out signal
//PARAMETERS
//PARAM NAME RANGE : DESCRIPTION :DEFAULT :UNITS
//N/A
//..............................................
//REUSE ISSUES
//Reset Strategy  : Synchronous active low reset
//Clock Domains   : clk
//Critical Timing : N/A
//Test features   : Memory read and write operation
//AsynchronousI/F:  N/A
//Scan Methodology: N/A
//Instantiation   : N/A
//Synthesizable   : Y
//-FHDR.............................................
module router_sync(input clk,
		   input       rstn,
		   input       detect_add,
	     input  [1:0]data_in,
		   input       write_enb_reg,
		   input       empty_0,empty_1,empty_2,
		   input       full_0,full_1,full_2,
		   input       read_0,read_1,read_2,
		   output reg [2:0] write_enb,
		   output reg  fifo_full,
		   output      vld_out_0,vld_out_1,vld_out_2,		        
		   output reg soft_reset_0,soft_reset_1,soft_reset_2);


  reg [1:0]fifo_addr;// To capture the 2 bit address
  
  // To count 30 clock cycle for each destination
  reg [4:0]count_fifo_0_sft_rst;
  reg [4:0]count_fifo_1_sft_rst;
  reg [4:0]count_fifo_2_sft_rst;
  //generating address signal to the respective fifo

  always@(posedge clk)
    begin   
      if(~rstn)
       fifo_addr <= 0;
      else if(detect_add)
        fifo_addr <= data_in;      
    end
  //Logicto generate fifo_full signal
  always@(*)
    begin
      case(fifo_addr)
        2'b00:  fifo_full = full_0;
        2'b01:  fifo_full = full_1;
        2'b10:  fifo_full = full_2;
        default:fifo_full = 1'b0;
      endcase
    end


  //generating write enable to signal to the respective FIFO
  always@(*)
    begin
      if(write_enb_reg == 0)
         write_enb = 3'b000;
    else
      begin
        case(fifo_addr)
          2'b00: write_enb = 3'b001;
          2'b01: write_enb = 3'b010;
          2'b10: write_enb = 3'b100;
        default: write_enb = 3'b000;
       endcase
      end
end

  // signal to indicate valid write operation
  assign vld_out_0 = ~empty_0;
  assign vld_out_1 = ~empty_1;
  assign vld_out_2 = ~empty_2;

  //soft reset for FIFO_0
  always@(posedge clk)
    begin
      if(~rstn)
        begin
          count_fifo_0_sft_rst <= 5'b00001;
          soft_reset_0 <= 0;
        end
      else if(~vld_out_0)
        begin
          count_fifo_0_sft_rst <= 5'b00001;
          soft_reset_0 <= 0;
        end
       else if(read_0)
        begin
          count_fifo_0_sft_rst <= 5'b00001;
          soft_reset_0 <= 0;
        end
       else
          begin
             if(count_fifo_0_sft_rst ==5'd30)
               begin
                 soft_reset_0 <=  1;
                count_fifo_0_sft_rst <= 5'b00001;
               end
             else
               begin
                  count_fifo_0_sft_rst <= count_fifo_0_sft_rst + 1;
                  soft_reset_0 <=  0;
              end
          end
    end 
	
	
  //soft reset for FIFO_1
  always@(posedge clk)
    begin
      if(~rstn)
        begin
          count_fifo_1_sft_rst <= 5'b00001;
          soft_reset_1 <= 0;
        end
      else if(~vld_out_1)
        begin
          count_fifo_1_sft_rst <= 5'b00001;
          soft_reset_1 <= 0;
        end
       else if(read_1)
        begin
          count_fifo_1_sft_rst <= 5'b00001;
          soft_reset_1 <= 0;
        end     
     else
        begin
         if(count_fifo_1_sft_rst == 5'd30)
           begin
             soft_reset_1 <=  1;
             count_fifo_1_sft_rst <= 5'b00001;
           end
         else
          begin
            count_fifo_1_sft_rst <= count_fifo_1_sft_rst + 1;
            soft_reset_1 <=  0;
          end
        end
   end 

  //soft reset for FIFO_2
  always@(posedge clk)
    begin
      if(~rstn)
        begin
          count_fifo_2_sft_rst <= 5'b00001;
          soft_reset_2 <= 0;
        end
     else if(~vld_out_2)
        begin
          count_fifo_2_sft_rst <= 5'b00001;
          soft_reset_2 <= 0;
        end
       else if(read_2)
        begin
          count_fifo_2_sft_rst <= 5'b00001;
          soft_reset_2 <= 0;
        end    
      else
        begin
         if(count_fifo_2_sft_rst == 5'd30)
           begin
             soft_reset_2 <=  1;
             count_fifo_2_sft_rst <= 5'b00001;
           end
         else
          begin
            count_fifo_2_sft_rst <= count_fifo_2_sft_rst + 1;
            soft_reset_2 <=  0;
          end
        end
   end 
 endmodule
