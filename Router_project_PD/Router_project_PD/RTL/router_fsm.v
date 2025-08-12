//+FHDR..................................
//Copyright 2025 - Maven Silicon Softech Pvt Ltd.All Rights Reserved
//Maven Silicon Confidential Proprietary
//.......................................
//FILE NAME     : router_fsm.v
//DEPARTMENT    : L&D
//AUTHOR        : maven-silicon
//AUTHOR'S EMAIL: 
//........................................
//RELEASE HISTORY
//VERSION DATE   : 1
//AUTHOR         : 
//DESCRIPTION    : To generate control signals required by other blocks
//..............................................
//KEYWORDS : N/A
//..............................................
//PURPOSE  : To generate control signal required by other blocks
//PARAMETERS
//PARAM NAME RANGE : DESCRIPTION :DEFAULT :UNITS
//N/A
//..............................................
//REUSE ISSUES
//Reset Strategy  : Synchronous active low reset
//Clock Domains   : clk
//Critical Timing : N/A
//Test features   : State transitions path verified
                    //TASK1- DA-LFD-LD-LP-CPE-DA 
                    //TASK2 - DA-LFD-LD-FFS-LAF-LP-CPE-DA
                    //TASK3- DA-LFD-LD-FFS-LAF-LD-LP-CPE-DA
                    //TASK4- DA-LFD-LD-LP-CPE-FFS-LAF-DA

//AsynchronousI/F:  N/A
//Scan Methodology: N/A
//Instantiation   : N/A
//Synthesizable   : Y
//-FHDR.............................................
//`timescale 1ns/1ps
module router_fsm(input clk,
		  input fifo_empty_0,fifo_empty_1,fifo_empty_2,
		  input fifo_full,
		  input pkt_valid,
		  input [1:0]data_in,
		  input parity_done,
		  input low_packet_valid,
		  input rstn, 
	          input soft_reset_0,soft_reset_1,soft_reset_2,

		  output busy,   
		  output detect_add,
		  output write_enb_reg,       
	      output ld_state,       
		  output laf_state,    
		  output lfd_state,      
		  output full_state,      
		  output reset_int_reg); 

    reg[7:0]present_state;
    reg[7:0]next_state;
    reg[1:0]fsm_data_in;

    localparam  DECODE_ADDRESS   =  8'd1;
    localparam  LOAD_FIRST_DATA      =  8'd2;
    localparam  LOAD_DATA          =  8'd4;
    localparam  FIFO_FULL_STATE   =  8'd8;
    localparam  LOAD_AFTER_FULL   =  8'd16;
    localparam  LOAD_PARITY          =  8'd32;
    localparam  WAIT_TILL_EMPTY    =  8'd64;
    localparam  CHECK_PARITY_ERROR      = 8'd128;

    // latching the address of FIFO
 

 always@(posedge clk)
    begin
    
      if(~rstn)
       fsm_data_in <= 0;
      else if(detect_add)
        fsm_data_in <= data_in;
    end

   //present state logic
   always@(posedge clk)
     begin
       if(!rstn)
         present_state <= DECODE_ADDRESS;     
      else if(soft_reset_0  && fsm_data_in[1:0] == 2'b00|| soft_reset_1 && fsm_data_in[1:0] == 2'b01|| soft_reset_2 && fsm_data_in[1:0] == 2'b10)     
         present_state <= DECODE_ADDRESS;   
       else
         present_state <= next_state;  
     end
  
   //next state logic
   always@(*)
     begin
next_state =DECODE_ADDRESS ;
       case(present_state)
         DECODE_ADDRESS :
                       begin
                          if((pkt_valid ==1 && data_in  == 2'b00 && fifo_empty_0==1) || (pkt_valid ==1 && data_in == 2'b01 && fifo_empty_1==1) || (pkt_valid ==1&&data_in  == 2'b10 && fifo_empty_2==1))
                           
                                    next_state =LOAD_FIRST_DATA;
                               else if((pkt_valid ==1 && data_in  == 2'b00 && fifo_empty_0==0) || (pkt_valid ==1 &&  data_in  == 2'b01 && fifo_empty_1==0) || (pkt_valid ==1 && data_in  == 2'b10 && fifo_empty_2==0))
 
                                   next_state = WAIT_TILL_EMPTY;
                                        
                          else
                            next_state = DECODE_ADDRESS;
                       end
                    
              
        LOAD_FIRST_DATA   :
                 
                        next_state = LOAD_DATA;
                
        LOAD_DATA  :
                  begin
                      if(fifo_full ==1)
                         next_state = FIFO_FULL_STATE ;
                      else
                        begin
                          if(pkt_valid == 0)
                             next_state = LOAD_PARITY;
                         else
                            next_state = LOAD_DATA;
                        end
                  end
                               
        FIFO_FULL_STATE:
                   begin
                     if(fifo_full == 0)
                        next_state = LOAD_AFTER_FULL;
                     else 
                        next_state = FIFO_FULL_STATE;
                   end

        LOAD_AFTER_FULL  :
                    begin
                       if(parity_done ==1)
                         next_state = DECODE_ADDRESS;
                       else 
                         begin
                           if(low_packet_valid == 1)
                              next_state = LOAD_PARITY;
                           else
                             next_state = LOAD_DATA;
                        end
                    end

        LOAD_PARITY     : 
              
                     next_state = CHECK_PARITY_ERROR;
              
        WAIT_TILL_EMPTY  : 
                   begin
                     if((fifo_empty_0 ==0 && fsm_data_in[1:0] == 2'b00)|| (fifo_empty_1 ==0&& fsm_data_in[1:0] == 2'b01)|| (fifo_empty_2 ==0 && fsm_data_in[1:0] == 2'b10))
                        next_state = WAIT_TILL_EMPTY;
                     else
                        next_state = LOAD_FIRST_DATA;
                   end
       CHECK_PARITY_ERROR :   
                  begin
                    if(fifo_full == 0)
                      next_state = DECODE_ADDRESS;
                    else
                      next_state = FIFO_FULL_STATE;
                 end 
    endcase
end
 
  assign detect_add =(present_state == DECODE_ADDRESS)?1'b1:1'b0;
  assign lfd_state =(present_state == LOAD_FIRST_DATA)?1'b1 :1'b0;
  
  assign ld_state =(present_state == LOAD_DATA)?1'b1:1'b0;
  
  assign full_state =(present_state == FIFO_FULL_STATE)?1'b1:1'b0;
  assign laf_state = (present_state == LOAD_AFTER_FULL)?1'b1:1'b0;
  assign reset_int_reg = (present_state == CHECK_PARITY_ERROR)?1'b1:1'b0;



  assign busy = (present_state == LOAD_FIRST_DATA    || present_state == CHECK_PARITY_ERROR      || 
                 present_state == LOAD_PARITY       ||present_state == LOAD_AFTER_FULL  || 
                 present_state == WAIT_TILL_EMPTY   || present_state == FIFO_FULL_STATE )? 1'b1 :1'b0;


  assign write_enb_reg = (present_state == LOAD_DATA   ||  present_state == LOAD_AFTER_FULL  ||  
                          present_state == LOAD_PARITY)? 1'b1: 1'b0;
endmodule

