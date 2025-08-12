//+FHDR..................................
//Copyright 2025 - Maven Silicon Softech Pvt Ltd.All Rights Reserved
//Maven Silicon Confidential Proprietary
//.......................................
//FILE NAME     : router_reg.v
//DEPARTMENT    : L&D
//AUTHOR        : maven-silicon
//AUTHOR'S EMAIL: 
//........................................
//RELEASE HISTORY
//VERSION DATE   : 1
//AUTHOR         : 
//DESCRIPTION    : To load the packet that is being driven from source by using control signals generated from FSM 
//..............................................
//KEYWORDS : N/A
//..............................................
//PURPOSE  : To load the packet that is being driven from source by using control signals generated from FSM 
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
module router_reg(input clk,rstn,pkt_valid,fifo_full,detect_add,ld_state,
                         laf_state,full_state,lfd_state,rst_int_reg,
                  input [7:0]data_in,
                  output reg err,parity_done,low_packet_valid,
                  output reg [7:0]dout);
  reg[7:0] header_byte;
  reg[7:0] fifo_full_state_byte;
  reg[7:0] internal_parity;
  reg[7:0] packet_parity;
  


   //parity internal register logic/////
   always@(posedge clk)
     begin
       if(!rstn)
          internal_parity <= 1'b0;
       else if(detect_add)
          internal_parity <= 1'b0;           
       else  if(lfd_state)
          internal_parity <= internal_parity ^ header_byte;  
      else if(ld_state && pkt_valid && !full_state) 	   
          internal_parity <= internal_parity ^ data_in;
       else
          internal_parity <= internal_parity;
     end
        


   //packet_parity_byte logic//////
   always@(posedge clk)
     begin
       if(!rstn)
           packet_parity <= 1'b0;
       else if(detect_add)
           packet_parity <= 1'b0;
       else if((ld_state && !pkt_valid && ~fifo_full)||(laf_state & low_packet_valid & ~parity_done))	
           packet_parity <=  data_in;
       else
           packet_parity <=  packet_parity; 
     end

   //error output logic??
   always@(posedge clk)
     begin
       if(!rstn)
           err <= 1'b0;
       else if (!parity_done)
           err <= 1'b0;
       else if(internal_parity!= packet_parity)
           err <=1'b1;
       else
           err <=1'b0;
     end

  //parity_done output logic
  always@(posedge clk)
     begin
       if(!rstn)
          parity_done <= 1'b0;       
       else if((ld_state && ~fifo_full && ~pkt_valid) || (laf_state && low_packet_valid && ~parity_done))
          parity_done <= 1'b1;
       else if(detect_add)
           parity_done <= 1'b0;          
     end
 
   //low_packet_valid logic   
   always@(posedge clk)
     begin
       if(!rstn)
         low_packet_valid <= 0;
       else if(ld_state && ~pkt_valid)
         low_packet_valid <=1'b1;
       else if(rst_int_reg)
         low_packet_valid <=1'b0;
     end
  
   //Header register
   always@(posedge clk)
     begin
       if(!rstn)
          header_byte <= 8'h00;
       else if(detect_add && pkt_valid && data_in[1:0] != 2'b11)
          header_byte <= data_in;// latching of header byte
       else 
          header_byte <=  header_byte;
     end

   //data_out output logic
   always@(posedge clk)
     begin
       if(!rstn)
         begin
            dout <= 8'h00;
             fifo_full_state_byte <= 8'h00;
         end
       else 
         begin
            if(lfd_state)
                dout <= header_byte;         
           else if(ld_state && !fifo_full)
                dout  <= data_in;// latching of payload data
           else if(ld_state && fifo_full)
                fifo_full_state_byte <= data_in;
           else if(laf_state)
                dout <= fifo_full_state_byte;
           else
               dout<=dout;
         end
    end 
                
endmodule

                  