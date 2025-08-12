//+FHDR..................................
//Copyright 2025 - Maven Silicon Softech Pvt Ltd.All Rights Reserved
//Maven Silicon Confidential Proprietary
//.......................................
//FILE NAME     : router_top.v
//DEPARTMENT    : L&D
//AUTHOR        : maven-silicon
//AUTHOR'S EMAIL: 
//........................................
//RELEASE HISTORY
//VERSION DATE   : 1
//AUTHOR         : 
//DESCRIPTION    : To integrate all submodules and make the top module
//..............................................
//KEYWORDS : N/A
//..............................................
//PURPOSE  : To integrate all submodules and make the top module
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

module router_top(input clk,rstn,read_enb_0,read_enb_1,read_enb_2,pkt_valid,
                  input [7:0]data_in,
                  output valid_out_0,valid_out_1,valid_out_2,error,busy,
                  output [7:0]data_out_0,[7:0]data_out_1,[7:0]data_out_2);
  wire [2:0]write_enb;
  wire [7:0]dout;

fifo_router FIFO_0(.clk       (clk),
                   .wr  	    (write_enb[0]),
                   .rd  	    (read_enb_0),
                   .data_in 	(dout),
                   .data_out 	(data_out_0),
                   .empty  	  (empty_0),
                   .full  	  (full_0),
                   .rstn    	(rstn),
                   .sft_rst	  (soft_reset_0),
                   .lfd_state	(lfd_state)
                    );
                    
fifo_router FIFO_1(.clk           (clk),
                   .wr            (write_enb[1]),
                   .rd            (read_enb_1),
                   .data_in       (dout),
                   .data_out      (data_out_1),
                   .empty         (empty_1),
                   .full          (full_1),
                   .rstn          (rstn),
                   .sft_rst       (soft_reset_1),
	                 .lfd_state     (lfd_state)
	                 );

fifo_router FIFO_2(.clk           (clk),
	                 .wr            (write_enb[2]),
	                 .rd            (read_enb_2),
	                 .data_in       (dout),
	                 .data_out      (data_out_2),
	                 .empty         (empty_2),
	                 .full          (full_2),
	                 .rstn          (rstn),
	                 .sft_rst       (soft_reset_2),
	                 .lfd_state     (lfd_state)
	                 );

fsm_router FSM(.clk             (clk),          
              .busy             (busy),
              .fifo_empty_0     (empty_0),
              .fifo_empty_1     (empty_1),
              .fifo_full        (fifo_full),           
              .fifo_empty_2     (empty_2),
              .pkt_valid        (pkt_valid),   
              .data_in          (data_in[1:0]),
              .parity_done      (parity_done),
              .low_packet_valid (low_packet_valid),
              .detect_add       (detect_add),
              .write_enb_reg    (write_enb_reg),
              .rstn             (rstn),  
              .ld_state         (ld_state),
              .laf_state        (laf_state),
              .lfd_state        (lfd_state),
              .full_state       (full_state),
              .reset_int_reg    (reset_int_reg),
              .soft_reset_0     (soft_reset_0),
              .soft_reset_1     (soft_reset_1),
              .soft_reset_2     (soft_reset_2)
              );  
router_sync SYNCHONIZER (.clk           (clk),
                         .rstn          (rstn),
		                     .detect_add    (detect_add),
		                     .data_in       (data_in[1:0]),
	                       .empty_0       (empty_0),
		                     .empty_1       (empty_1),
		                     .empty_2       (empty_2),
	                       .full_0        (full_0),
	                       .full_1        (full_1),
	                       .full_2        (full_2),
	                       .write_enb_reg (write_enb_reg),
		                     .write_enb     (write_enb),
		                     .fifo_full     (fifo_full),
		                     .vld_out_0     (valid_out_0),
		                     .vld_out_1     (valid_out_1),
		                     .vld_out_2     (valid_out_2),
		                     .soft_reset_0  (soft_reset_0),
		                     .soft_reset_1  (soft_reset_1),
	                       .soft_reset_2  (soft_reset_2),
		                     .read_0        (read_enb_0),
	                       .read_1        (read_enb_1),
		                     .read_2        (read_enb_2)
                         );


reg_router ROUTER_REGISTER(.clk             (clk),
	      	                 .rstn            (rstn),
	                         .pkt_valid       (pkt_valid),
		                       .data_in         (data_in),
		                       .fifo_full       (fifo_full),
		                       .detect_add      (detect_add), 
		                       .lfd_state       (lfd_state),
		                       .ld_state        (ld_state),
		                       .laf_state       (laf_state),
		                       .full_state      (full_state),
		                       .rst_int_reg     (reset_int_reg),
	                         .parity_done     (parity_done),
		                       .low_packet_valid(low_packet_valid),
		                       .dout            (dout),
		                       .err             (error)
	                        );
endmodule 

                 