//+FHDR..................................
//Copyright 2025 - Maven Silicon Softech Pvt Ltd.All Rights Reserved
//Maven Silicon Confidential Proprietary
//.......................................
//FILE NAME     : router_fifo.v
//DEPARTMENT    : L&D
//AUTHOR        : maven-silicon
//AUTHOR'S EMAIL: 
//........................................
//RELEASE HISTORY
//VERSION DATE   : 1
//AUTHOR         : 
//DESCRIPTION    : To store the packets that is recieved from source
//..............................................
//KEYWORDS : N/A
//..............................................
//PURPOSE  : To store the packets that is recieved from source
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
//`timescale 1ns/1ps
module router_fifo(clk,rstn,sft_rst,rd,wr,lfd_state,data_in,empty,full,data_out);
			input clk,rstn,sft_rst,rd,wr,lfd_state;
			input [7:0]data_in;
			output  empty,full;
			output reg [7:0]data_out;

	reg [8:0]mem[0:15]; //defining 16 *9 memory(MSB bit is used to store the lfd_state which is used to detect 
	reg [6:0]fifo_counter;// To check if the packet is read completely

	reg[4:0]rd_pt,wr_pt; //used to point the address of FIFO
	reg lfd_state_s;
    integer i;// To initialise memory to 0

	always@(posedge clk)
         begin
	  if(!rstn)
		lfd_state_s <= 0;
               else
                 lfd_state_s <= lfd_state;
		end
    //Logic for incrementing address of memory
	always @(posedge clk)
	 begin
	  if(!rstn)
	    begin
		 rd_pt <= 5'b00000;
		 wr_pt <= 5'b00000;              
	    end
      else if(sft_rst)
	    begin
		 rd_pt <= 5'b00000;
		 wr_pt <= 5'b00000;
	    end
      else 
         begin
           if(!full && wr)
		     wr_pt <= wr_pt + 1'b1;
           if(!empty && rd)
		     rd_pt <= rd_pt + 1'b1;     
         end
     end

    //FIFO down-counter logic to check if the packet is read completely
    always@(posedge clk)
      begin
	    if(!rstn)
	       begin
	         fifo_counter <= 0;
	       end
	    else if(sft_rst)
	       begin
	          fifo_counter <= 0;
	       end
	    else 
		 begin
		  if(rd & ~empty)
	        begin
	         if(mem[rd_pt[3:0]][8] == 1'b1 )
		      fifo_counter <= mem[rd_pt[3:0]][7:2] + 1'b1;// latching of payload length				  
	 	     else if(fifo_counter != 0)
	    	   fifo_counter <= fifo_counter - 1'b1;
            end			   
         end
	   end
         


	// read operation
	always@(posedge clk)
	  begin
	    if(!rstn)
		  data_out<=8'b00000000;	
	    else if(sft_rst)
		  data_out<=8'bzzzzzzzz;             
	    else if ((fifo_counter == 0) && (data_out !=0))         
		  data_out <= 8'dz;
		else if(rd && ~empty) 
		  data_out <= mem[rd_pt[3:0]];
	   end
                


	//write operation
	always@(posedge clk)
	  begin
	   if(!rstn)
		 begin
		   for(i = 0;i < 16;i=i+1)
			begin
			   mem[i] <= 0;
			end
		 end
       else if(sft_rst)
		 begin
		   for(i = 0;i < 16;i=i+1)
			begin
			   mem[i] <= 0;
			end
		 end
	   else if(wr && !full)		         
		    {mem[wr_pt[3:0]][8],mem[wr_pt[3:0]][7:0]}<= {lfd_state_s,data_in};
      end
	  
   //Empty & Full Logic
   assign full= (wr_pt=={~rd_pt[4],rd_pt[3:0]})?1'b1:1'b0;
   assign empty=(wr_pt== rd_pt)?1'b1:1'b0;


endmodule


