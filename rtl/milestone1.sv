`timescale 1ns/100ps
`ifndef DISABLE_DEFAULT_NET
`default_nettype none
`endif

`include "define_state.h"

// This is the top module (same as experiment4 from lab 5 - just module renamed to "project")
// It connects the UART, SRAM and VGA together.
// It gives access to the SRAM for UART and VGA
module milestone1 (

    input logic clock,
    input logic resetn,
    
    input logic[15:0] SRAM_read_data,
    
    output logic[17:0] SRAM_address,
    output logic[15:0] SRAM_write_data,
    output logic SRAM_we_n,
    output logic M1_stop,
    input logic M1_start
);


logic [31:0] U_prime;
logic [31:0] V_prime;

logic [31:0] U [5:0];
logic [31:0] V [5:0];

logic [31:0] Y_buf;
logic [31:0] U_buf;
logic [31:0] V_buf;


logic [31:0] R_even;
//logic [31:0] R_even_buf;
logic [31:0] R_odd;
//logic [31:0] R_odd_buf;

logic [31:0] G_even;
//logic [31:0] G_even_buf;
logic [31:0] G_odd;
//logic [31:0] G_odd_buf;

logic [31:0] B_even;
//logic [31:0] B_even_buf;
logic [31:0] B_odd;
//logic [31:0] B_odd_buf;

logic [17:0] Y_counter;
logic [17:0] Y_counter_0;
logic [17:0] U_counter;
logic [17:0] U_counter_0;
logic [17:0] V_counter;
logic [17:0] V_counter_0;
logic [17:0] RGB_counter;
logic [17:0] RGB_counter_0;
logic [7:0] LO_counter;

logic [31:0] mult1_op1;
logic [31:0] mult2_op1;
logic [31:0] mult3_op1;
logic [31:0] mult4_op1;

logic [31:0] mult1_op2;
logic [31:0] mult2_op2;
logic [31:0] mult3_op2;
logic [31:0] mult4_op2;

logic [63:0] mult1int;
logic [63:0] mult2int;
logic [63:0] mult3int;
logic [63:0] mult4int;

logic [31:0] mult1;
logic [31:0] mult2;
logic [31:0] mult3;
logic [31:0] mult4;

logic U_read;
logic last_address;

logic last_U;
logic last_V;

assign mult1 = mult1int[31:0];
assign mult2 = mult2int[31:0];
assign mult3 = mult3int[31:0];
assign mult4 = mult4int[31:0];

assign mult1int = mult1_op1 * mult1_op2;
assign mult2int = mult2_op1 * mult2_op2;
assign mult3int = mult3_op1 * mult3_op2;
assign mult4int = mult4_op1 * mult4_op2;


//always_comb begin	
//	
//	if (R_even_buf[15] == 1'b1) R_even = 32'b0;
//	else if (|R_even_buf[14:8] == 7'b1) R_even = 32'd255;
//	else R_even = R_even_buf[14:8]; //assign statement
//			
//	if (G_even_buf[15] == 1'b1) begin
//		G_even = 32'b0;
//	end else if (|G_even_buf[14:8] == 7'b1) begin
//		G_even = 32'd255;
//	end else begin
//		G_even = G_even_buf[14:8];
//	end
//	
//	if (B_even_buf[15] == 1'b1) B_even  = 32'b0;
//	else if (|B_even_buf[14:8] == 7'b1) B_even = 32'd255;
//	else B_even_buf = B_even;
//			
//	if (R_odd_buf[15] == 1'b1) R_odd = 32'b0;
//	else if (|R_odd_buf[14:8] == 7'b1) R_odd = 32'd255;
//	else R_odd = R_odd_buf[14:8];
//
//	if (G_odd_buf[15] == 1'b1) G_odd = 32'b0;
//	else if (|G_odd_buf[14:8] == 7'b1) G_odd = 32'd255;
//	else G_odd = G_odd_buf[14:8];
//		
//	
//	if (B_odd_buf[15] == 1'b1) B_odd  = 32'b0;
//	else if (|B_odd[14:8] == 7'b1) B_odd = 32'd255;
//	else B_odd = B_odd_buf[14:8];
//	
//	
//	
//end
m1_state_type m1_state;

always_ff @ (posedge clock or negedge resetn) begin
	if (~resetn) begin 
		m1_state <= S_M1_IDLE;

		U_prime <= 32'b0;
		V_prime <= 32'b0;
		
		U[0] <= 32'b0;
		U[1] <= 32'b0;
		U[2] <= 32'b0;
		U[3] <= 32'b0;
		U[4] <= 32'b0;
		U[5] <= 32'b0;
		
		V[0] <= 32'b0;
		V[1] <= 32'b0;
		V[2] <= 32'b0;
		V[3] <= 32'b0;
		V[4] <= 32'b0;
		V[5] <= 32'b0;
		
		Y_buf <= 32'b0;

		U_buf <= 32'b0;
		V_buf <= 32'b0;
		
		R_even <= 32'b0;
		//R_even_buf <= 32'b0;
		R_odd <= 32'b0;
		//R_odd_buf <= 32'b0;
		
		G_even <= 32'b0;
		//G_even_buf <= 32'b0;
		G_odd <= 32'b0;
		//G_odd_buf <= 32'b0;
		
		B_even <= 32'b0;
		//B_even_buf <= 32'b0;
		B_odd <= 32'b0;
		//B_odd_buf <= 32'b0;
		
		Y_counter <= 18'd0;
		Y_counter_0 <= 18'd0;
		U_counter <= 18'd38400;
		U_counter_0 <= 18'd38400;
		V_counter <= 18'd57600;
		V_counter_0 <= 18'd57600;
		RGB_counter <= 18'd146944;
		RGB_counter_0 <= 18'd146944;
		LO_counter <= 8'b0;
		
//		mult1 <= 32'd0; //clipped output from the long output (-int)
//		mult2 <= 32'd0;
//		mult3 <= 32'd0;
//		mult4 <= 32'd0;
		
		//operands
		mult1_op1 <= 32'd0;
		mult2_op1 <= 32'd0;
		mult3_op1 <= 32'd0;
		mult4_op1 <= 32'd0;
		
		mult1_op2 <= 32'd0;
		mult2_op2 <= 32'd0;
		mult3_op2 <= 32'd0;
		mult4_op2 <= 32'd0;
		
		U_read <= 1'b1;
		
		last_address <= 1'b0;
		
		last_U <= 1'b0;
		last_V <= 1'b0;
		
		M1_stop <= 1'b0;
		
	end else begin
		case (m1_state)
		
		S_M1_IDLE: begin
			LO_counter <= 8'b0;
			M1_stop <= 1'b0;
			U_prime <= 32'b0;
			V_prime <= 32'b0;
			
			U[0] <= 32'b0;
			U[1] <= 32'b0;
			U[2] <= 32'b0;
			U[3] <= 32'b0;
			U[4] <= 32'b0;
			U[5] <= 32'b0;
			
			V[0] <= 32'b0;
			V[1] <= 32'b0;
			V[2] <= 32'b0;
			V[3] <= 32'b0;
			V[4] <= 32'b0;
			V[5] <= 32'b0;
			
			Y_buf <= 32'b0;
			U_buf <= 32'b0;
			V_buf <= 32'b0;
			
			R_even <= 32'b0;
			//R_even_buf <= 32'b0;
			R_odd <= 32'b0;
			//R_odd_buf <= 32'b0;
			
			G_even <= 32'b0;
			//G_even_buf <= 32'b0;
			G_odd <= 32'b0;
			//G_odd_buf <= 32'b0;
			
			B_even <= 32'b0;
			//B_even_buf <= 32'b0;
			B_odd <= 32'b0;
			//B_odd_buf <= 32'b0;
			
			mult1_op1 <= 32'd0;
			mult2_op1 <= 32'd0;
			mult3_op1 <= 32'd0;
			mult4_op1 <= 32'd0;
			
			mult1_op2 <= 32'd0;
			mult2_op2 <= 32'd0;
			mult3_op2 <= 32'd0;
			mult4_op2 <= 32'd0;
			
//			mult1 <= 32'd0; //clipped output from the long output (-int)
//			mult2 <= 32'd0;
//			mult3 <= 32'd0;
//			mult4 <= 32'd0;
			
			if (M1_start == 1'b1) begin
				m1_state <= S_LI_Prepare;
				SRAM_we_n <= 1'b1;
				
			end	
		end
		S_LI_Prepare: begin
			SRAM_we_n <= 1'b1;
			Y_counter_0 <= Y_counter;
			U_counter_0 <= U_counter;
			V_counter_0 <= V_counter;
			RGB_counter_0 <= RGB_counter;
			last_address <= 1'b0;
			last_U <= 1'b0;
			last_V <= 1'b0;
			
			SRAM_address <= U_counter;
			U_counter <= U_counter + 18'd1;
			
			m1_state <= S_LI_0;
		end
		
		S_LI_0: begin
			SRAM_address <= V_counter;
			V_counter <= V_counter + 18'd1;
			
			m1_state <= S_LI_1;
		end
		
		S_LI_1: begin
			SRAM_address <= U_counter;
			U_counter <= U_counter + 18'd1;
			
			m1_state <= S_LI_2;
		end
		
		S_LI_2: begin
			SRAM_address <= V_counter;
			V_counter <= V_counter + 18'd1;
			
			U[3] <= SRAM_read_data[7:0];
			U[2] <= SRAM_read_data[15:8];
			U[1] <= SRAM_read_data[15:8];
			U[0] <= SRAM_read_data[15:8];
			
			m1_state <= S_LI_3;
		end
		
		S_LI_3: begin
			SRAM_address <= Y_counter;
			Y_counter <= Y_counter + 18'd1;
			
			V[3] <= SRAM_read_data[7:0];
			V[2] <= SRAM_read_data[15:8];
			V[1] <= SRAM_read_data[15:8];
			V[0] <= SRAM_read_data[15:8];			
			
			m1_state <= S_LI_4;
		end
		
		S_LI_4: begin
			SRAM_address <= U_counter;
			U_counter <= U_counter + 18'd1;
			
			U[5] <= SRAM_read_data[7:0];
			U[4] <= SRAM_read_data[15:8];
			
			mult1_op1 <= 32'd21;
			mult1_op2 <= U[0];
			mult2_op1 <= 32'd52;
			mult2_op2 <= U[1];
			mult3_op1 <= 32'd21;
			mult3_op2 <= V[0];
			mult4_op1 <= 32'd52;
			mult4_op2 <= V[1];

			m1_state <= S_LI_5;
		end
		
		S_LI_5: begin			
			
			V[5] <= SRAM_read_data[7:0];
			V[4] <= SRAM_read_data[15:8]; 
			
			U_prime <= mult1 - mult2;
			V_prime <= mult3 - mult4;
			
			mult1_op1 <= 32'd159;
			mult1_op2 <= U[2];
			mult2_op1 <= 32'd159;
			mult2_op2 <= U[3];
			mult3_op1 <= 32'd159;
			mult3_op2 <= V[2];
			mult4_op1 <= 32'd159;
			mult4_op2 <= V[3];

			m1_state <= S_LI_6;
		end
		
		S_LI_6: begin			
			Y_buf <= SRAM_read_data;
			 
			U_prime <= U_prime + mult1 + mult2;
			V_prime <= V_prime + mult3 + mult4;
			
			mult1_op1 <= 32'd52;
			mult1_op2 <= U[4];
			mult2_op1 <= 32'd21;
			mult2_op2 <= U[5];
			mult3_op1 <= 32'd52;
			mult3_op2 <= V[4];
			mult4_op1 <= 32'd21;
			mult4_op2 <= V[5];
			
			m1_state <= S_LI_7;
		end
		
		S_LI_7: begin
			SRAM_address <= V_counter;
			V_counter <= V_counter + 18'd1;
			
			U_buf <= SRAM_read_data;
			
			U_prime <= (U_prime - mult1 + mult2 + 32'd128) >>> 8;
			V_prime <= (V_prime - mult3 + mult4 + 32'd128) >>> 8;
			
			mult1_op1 <= 32'd76284;
			mult1_op2 <= Y_buf[15:8]-32'd16;
			
			mult2_op1 <= 32'd104595;
			mult2_op2 <= V[2]-32'd128;
			
			mult3_op1 <= 32'd25624;
			mult3_op2 <= U[2]-32'd128;
			
			mult4_op1 <= 32'd53281;
			mult4_op2 <= V[2]-32'd128;
			
			m1_state <= S_LI_8;
		end
		
		S_LI_8: begin
			SRAM_address <= Y_counter;
			Y_counter <= Y_counter + 18'd1;
			
			R_even <= (mult1 + mult2); //>>>16
			G_even <= (mult1 - mult3 - mult4);
			B_even <= mult1;
			
			mult1_op1 <= 32'd132251;
			mult1_op2 <= U[2]-32'd128;
			
			mult2_op1 <= 32'd76284;
			mult2_op2 <= Y_buf[7:0]-32'd16;
			
			mult3_op1 <= 32'd104595;
			mult3_op2 <= V_prime-32'd128;
			
			mult4_op1 <= 32'd25624;
			mult4_op2 <= U_prime-32'd128;
			
			m1_state <= S_LI_9;
		end
		
		S_LI_9: begin			
			R_odd <= (mult2 + mult3);
			G_odd <= mult2 - mult4;
			B_even <= (B_even + mult1);
			B_odd <= mult2;
			
//			R_even_buf <= R_even;
//			G_even_buf <= G_even;

			if (R_even[31] == 1'b1) R_even <= 32'd0;
			else if (|R_even[30:24] == 7'd1) R_even <= 32'd255;
			else R_even <= {24'd0, R_even[23:16]}; //assign statement
			
			if (G_even[31] == 1'b1) G_even <= 32'd0;
			else if (|G_even[30:24] == 7'd1) G_even <= 32'd255;
			else G_even <= {24'd0, G_even[23:16]}; //assign statement
			
//			if (G_even_buf[15] == 1'b1) begin
//				G_even = 32'b0;
//			end else if (|G_even_buf[14:8] == 7'b1) begin
//				G_even = 32'd255;
//			end else begin
//				G_even = G_even_buf[14:8];
//			end
			
			mult1_op1 <= 32'd53281;
			mult1_op2 <= V_prime-32'd128;
			
			mult2_op1 <= 32'd132251;
			mult2_op2 <= U_prime-32'd128;			
			
			m1_state <= S_LI_10;
		end
		
		S_LI_10: begin
			SRAM_address <= RGB_counter;
			RGB_counter <= RGB_counter + 18'd1;
			SRAM_we_n <= 1'b0;
			SRAM_write_data <= {R_even[7:0], G_even[7:0]};			
		
			V_buf <= SRAM_read_data;
			
			G_odd <= (G_odd - mult1);
			B_odd <= (B_odd + mult2);
			
//			B_even_buf <= B_even;
//			R_odd_buf <= R_odd;

			if (B_even[31] == 1'b1) B_even <= 32'd0;
			else if (|B_even[30:24] == 7'd1) B_even <= 32'd255;
			else B_even <= {24'd0, B_even[23:16]}; //assign statement
			
			if (R_odd[31] == 1'b1) R_odd <= 32'd0;
			else if (|R_odd[30:24] == 7'd1) R_odd <= 32'd255;
			else R_odd <= {24'd0, R_odd[23:16]}; //assign statement
			
			mult1_op1 <= 32'd21;
			mult1_op2 <= U[1];
			
			mult2_op1 <= 32'd52;
			mult2_op2 <= U[2];
			
			mult3_op1 <= 32'd21;
			mult3_op2 <= V[1];
			
			mult4_op1 <= 32'd52;
			mult4_op2 <= V[2];
			
			U[5] <= U_buf[15:8];
			U[4] <= U[5];
			U[3] <= U[4];
			U[2] <= U[3];
			U[1] <= U[2];
			U[0] <= U[1];
			
			V[5] <= SRAM_read_data[15:8]; 	
			V[4] <= V[5];
			V[3] <= V[4];
			V[2] <= V[3];
			V[1] <= V[2];
			V[0] <= V[1];
			
			U_read <= 1'b1;

			m1_state <= S_CC_0;
		end
		
		S_CC_0: begin
			if ((Y_counter-Y_counter_0) < 18'd161) Y_buf <= SRAM_read_data;
		
//			G_odd_buf <= G_odd;
//			B_odd_buf <= B_odd;

			if (G_odd[31] == 1'b1) G_odd <= 32'd0;
			else if (|G_odd[30:24] == 7'd1) G_odd <= 32'd255;
			else G_odd <= {24'd0, G_odd[23:16]}; //assign statement
			
			if (B_odd[31] == 1'b1) B_odd <= 32'd0;
			else if (|B_odd[30:24] == 7'd1) B_odd <= 32'd255;
			else B_odd <= {24'd0, B_odd[23:16]}; //assign statement
			
			SRAM_we_n <= 1'b0;
			SRAM_address <= RGB_counter;
			RGB_counter <= RGB_counter + 18'd1;
			SRAM_write_data <= {B_even[7:0], R_odd[7:0]};			
			
			U_prime <= mult1 - mult2;
			V_prime <= mult3 - mult4;

			mult1_op1 <= 32'd159;
			mult1_op2 <= U[2];
			
			mult2_op1 <= 32'd159;
			mult2_op2 <= U[3];
			
			mult3_op1 <= 32'd159;
			mult3_op2 <= V[2];
			
			mult4_op1 <= 32'd159;
			mult4_op2 <= V[3];
			
			m1_state <= S_CC_1;
		end
		
		S_CC_1: begin
//			if ((Y_counter-Y_counter_0) < 32'd159) Y_buf <= SRAM_read_data;
			SRAM_we_n <= 1'b0;
			SRAM_address <= RGB_counter;
			RGB_counter <= RGB_counter + 18'd1;
			SRAM_write_data <= {G_odd[7:0], B_odd[7:0]};
			
			mult1_op1 <= 32'd52;
			mult1_op2 <= U[4];
			
			mult2_op1 <= 32'd21;
			mult2_op2 <= U[5];
			
			mult3_op1 <= 32'd52;
			mult3_op2 <= V[4];
			
			mult4_op1 <= 32'd21;
			mult4_op2 <= V[5];
			
			U_prime <= U_prime + mult1 + mult2;
			V_prime <= V_prime + mult3 + mult4;
			
			m1_state <= S_CC_2;
		end

		S_CC_2: begin
			SRAM_we_n <= 1'b1;

			if (U_read == 1'b1) begin
				if (last_U == 1'b0) begin
					SRAM_address <= U_counter;
					if ((U_counter - U_counter_0) < 18'd80) U_counter <= U_counter + 18'd1;
				end
			end 
			
			else begin
				if (last_V == 1'b0) begin
					SRAM_address <= V_counter;
					if ((V_counter - V_counter_0) < 18'd780) V_counter <= V_counter + 18'd1;
				end
			end
			
//			SRAM_address <= RGB_counter;
//			RGB_counter <= RGB_counter + 18'd1;
//			SRAM_write_data <= {G_odd_buf[7:0], B_odd_buf[7:0]};
			
			U_prime <= (U_prime - mult1 + mult2 + 32'd128) >>> 8;
			V_prime <= (V_prime - mult3 + mult4 + 32'd128) >>> 8;

			mult1_op1 <= 32'd76284;
			mult1_op2 <= Y_buf[15:8]-32'd16;
			
			mult2_op1 <= 32'd104595;
			mult2_op2 <= V[2]-32'd128;
			
			mult3_op1 <= 32'd25624;
			mult3_op2 <= U[2]-32'd128;
			
			mult4_op1 <= 32'd53281;
			mult4_op2 <= V[2]-32'd128;
			
			m1_state <= S_CC_3;
		end
		
		S_CC_3: begin
			SRAM_we_n <= 1'b1;
			
			if ((Y_counter-Y_counter_0) < 18'd160) begin
				SRAM_address <= Y_counter;
				Y_counter <= Y_counter + 18'd1;
			end
			
			R_even <= (mult1 + mult2);
			G_even <= (mult1 - mult3 - mult4);
			B_even <= mult1;
			
			mult1_op1 <= 32'd132251;
			mult1_op2 <= U[2]-32'd128;
			
			mult2_op1 <= 32'd76284;
			mult2_op2 <= Y_buf[7:0]-32'd16;
			
			mult3_op1 <= 32'd104595;
			mult3_op2 <= V_prime-32'd128;
			
			mult4_op1 <= 32'd25624;
			mult4_op2 <= U_prime-32'd128;

			m1_state <= S_CC_4;
		end
		
		S_CC_4: begin
			SRAM_we_n <= 1'b1;			
			
			if (R_even[31] == 1'b1) R_even <= 32'd0;
			else if (|R_even[30:24] == 7'd1) R_even <= 32'd255;
			else R_even <= {24'd0, R_even[23:16]}; //assign statement
			
			if (G_even[31] == 1'b1) G_even <= 32'd0;
			else if (|G_even[30:24] == 7'd1) G_even <= 32'd255;
			else G_even <= {24'd0, G_even[23:16]}; //assign statement
			
			R_odd <= (mult2 + mult3);
			G_odd <= mult2 - mult4;
			B_even <= (B_even + mult1);
			B_odd <= mult2;
			
//			R_even_buf <= R_even;
//			G_even_buf <= G_even;			
			
			mult1_op1 <= 32'd53281;
			mult1_op2 <= V_prime-32'd128;
			
			mult2_op1 <= 32'd132251;
			mult2_op2 <= U_prime-32'd128;
			
			m1_state <= S_CC_5;
		end
		
		S_CC_5: begin
			if (U_read == 1'b1) begin
				if (last_U == 1'b0) begin 
					U_buf <= SRAM_read_data;
					if ((U_counter - U_counter_0) == 18'd80) last_U <= 1'b1;
				end
				U[5] <= U_buf[7:0]; 
				V[5] <= V_buf[7:0];
			end else begin
				if (last_V == 1'b0) begin 
					V_buf <= SRAM_read_data;
					V[5] <= SRAM_read_data[15:8];
					if ((V_counter - V_counter_0) == 18'd80) last_V <= 1'b1;
				end else V[5] <= V_buf[7:0];
				
				if ((U_counter-U_counter_0) < 18'd80) U[5] <= U_buf[15:8];
				else begin
					if (last_address == 1'b0) begin 
						U[5] <= U_buf[15:8];
						last_address <= 1'b1;
					end else U[5] <= U_buf[7:0];
				end
			end
			
			U_read <= ~U_read;
			
			if (B_even[31] == 1'b1) B_even <= 32'd0;
			else if (|B_even[30:24] == 7'd1) B_even <= 32'd255;
			else B_even <= {24'd0, B_even[23:16]}; //assign statement
			
			if (R_odd[31] == 1'b1) R_odd = 32'd0;
			else if (|R_odd[30:24] == 7'd1) R_odd <= 32'd255;
			else R_odd <= {24'd0, R_odd[23:16]}; //assign statement
			
			G_odd <= (G_odd - mult1);
			B_odd <= (B_odd + mult2);
			
//			B_even_buf <= B_even;
//			R_odd_buf <= R_odd;
			
			mult1_op1 <= 32'd21;
			mult1_op2 <= U[1];
			
			mult2_op1 <= 32'd52;
			mult2_op2 <= U[2];
			
			mult3_op1 <= 32'd21;
			mult3_op2 <= V[1];
			
			mult4_op1 <= 32'd52;
			mult4_op2 <= V[2];
			
			U[4] <= U[5];
			U[3] <= U[4];
			U[2] <= U[3];
			U[1] <= U[2];
			U[0] <= U[1];
				
			V[4] <= V[5];
			V[3] <= V[4];
			V[2] <= V[3];
			V[1] <= V[2];
			V[0] <= V[1];

			SRAM_address <= RGB_counter;
			RGB_counter <= RGB_counter + 18'd1;
			SRAM_we_n <= 1'b0;
			SRAM_write_data <= {R_even[7:0], G_even[7:0]};		
			
			//if (U_counter == 32'd79) U[4] <= 32'd159;
			
			if ((RGB_counter-RGB_counter_0) >= 18'd476) m1_state <= S_LO_1; //total max	//i think this isnt working
			else m1_state <= S_CC_0;			
		end
		
//		S_LO_0: begin
//			SRAM_we_n <= 1'b0;
//			SRAM_address <= RGB_counter;
//			RGB_counter <= RGB_counter + 18'd1;
//			SRAM_write_data <= {R_even[7:0], G_even[7:0]};
//			
//		
//			m1_state <= S_LO_1;
//		end
		
		S_LO_1: begin
			if (G_odd[31] == 1'b1) G_odd <= 32'd0;
			else if (|G_odd[30:24] == 7'd1) G_odd <= 32'd255;
			else G_odd <= {24'd0, G_odd[23:16]}; //assign statement
			
			if (B_odd[31] == 1'b1) B_odd <= 32'd0;
			else if (|B_odd[30:24] == 7'd1) B_odd <= 32'd255;
			else B_odd <= {24'd0, B_odd[23:16]}; //assign statement
		
			SRAM_we_n <= 1'b0;
			SRAM_address <= RGB_counter;
			RGB_counter <= RGB_counter + 18'd1;
			SRAM_write_data <= {B_even[7:0], R_odd[7:0]};
			
			m1_state <= S_LO_2;
		end
		
		S_LO_2: begin
			SRAM_we_n <= 1'b0;
			SRAM_address <= RGB_counter;
			RGB_counter <= RGB_counter + 18'd1;
			SRAM_write_data <= {G_odd[7:0], B_odd[7:0]};
			
			LO_counter <= LO_counter + 8'b1;
			//RGB_counter <= 18'd0;
			if (LO_counter == 8'd239) begin
				m1_state <= S_M1_IDLE;
				M1_stop <= 1'b1;
			end else begin
				m1_state <= S_LO_3;
			end
		end
		
		S_LO_3: begin
			m1_state <= S_LI_Prepare;
			SRAM_we_n <= 1'b1;
		end
		
		default: m1_state <= S_M1_IDLE;
		
		endcase
	end
end //all changes

endmodule
    
