
module TrafficLight(TL_A, TL_B, TL_C, clk, rst_n, PEDAST_SW, START, count); //
parameter  INITIAL = 0, //
		   AG_BR_CR=1,//  
		   AY_BR_CR=2,// 
		   AR_BG_CR=3,// 
		   AR_BY_CR=4,// 
		   AR_BR_CG=5,// 
		   AR_BR_CY=6,// 
		   PEDASTRIAN = 7; //

input PEDAST_SW, START, clk, rst_n; //
output reg[2:0] TL_A, TL_B, TL_C; // 
output reg[3:0] count = 0;// 
reg[2:0] currentstate, next_state; // 
reg DELAY_10TC = 0;  //
reg DELAY_10TC_en = 0;//
reg DELAY_2TC = 0;    //
reg DELAY_2TC_en = 0; //
reg PEDASTRIAN_COMPLETE = 0; //
reg PEDASTRIAN_en = 0; //

// NEXT STATE
always @(posedge clk or negedge rst_n)
begin
	if(~rst_n)
		currentstate <= INITIAL; //
	else 
		currentstate <= next_state; //
end

// FSM
always @(*)
begin
	case(currentstate)  //
	
	INITIAL: 
		begin
			TL_A <= 3'b100; //  
			TL_B <= 3'b100; //  
			TL_C <= 3'b100; //  
			DELAY_10TC_en <= 0;  //  
			DELAY_2TC_en <= 0;   //  
			if (START) next_state <= AG_BR_CR; else next_state <= INITIAL;
		end			

	AG_BR_CR: //   
		begin 
 			TL_A <= 3'b001; //  
			TL_B <= 3'b100; //  
			TL_C <= 3'b100; //  
			DELAY_10TC_en <= 1;  //  
			DELAY_2TC_en <= 0;   // 
			PEDASTRIAN_COMPLETE <= 0;
			if(DELAY_10TC) 
				begin
					next_state <= AY_BR_CR;  // 
					DELAY_10TC_en <= 0;      // 
				end
			else next_state <= AG_BR_CR;         // 
		end

	AY_BR_CR: //    
		begin 
			TL_A <= 3'b010; //  
			TL_B <= 3'b100; //  
			TL_C <= 3'b100; //  
			DELAY_10TC_en <= 0;  // 
			DELAY_2TC_en <= 1;   //  
			PEDASTRIAN_COMPLETE <= 0;
			if(DELAY_2TC) 
				begin
					next_state <= AR_BG_CR;  // 
					DELAY_2TC_en <= 0;        // 
				end
			else next_state <= AY_BR_CR;        // 
		end	
		
	AR_BG_CR: //   TRAFFIC LIGHTS A RED, B GREEN, C RED 
		begin 
			TL_A <= 3'b100; //  
			TL_B <= 3'b001; //  
			TL_C <= 3'b100; //  
			DELAY_10TC_en <= 1;  //  
			DELAY_2TC_en <= 0;   //  
			PEDASTRIAN_COMPLETE <= 0;
			if(DELAY_10TC) 
				begin
					next_state <= AR_BY_CR;  // 
					DELAY_10TC_en <= 0;      // 
				end
			else next_state <= AR_BG_CR;        // 
		end	
		
	AR_BY_CR: //   TRAFFIC LIGHTS A RED, B YELLOW, C RED 
		begin 
			TL_A <= 3'b100; //  
			TL_B <= 3'b010; //  
			TL_C <= 3'b100; //  
			DELAY_10TC_en <= 0;  //  
			DELAY_2TC_en <= 1;   //  
			PEDASTRIAN_COMPLETE <= 0;
			if(DELAY_2TC) 
				begin
					next_state <= AR_BR_CG;  // 
					DELAY_2TC_en <= 0;        // 
				end
			else next_state <=AR_BY_CR;        // 
		end
		
	AR_BR_CG: //   TRAFFIC LIGHTS A RED, B RED, C GREEN 
		begin 
			TL_A <= 3'b100; //  
			TL_B <= 3'b100; //  
			TL_C <= 3'b001; // 
			DELAY_10TC_en <= 1;  // 
			DELAY_2TC_en <= 0;   // 
			PEDASTRIAN_COMPLETE <= 0;
			if(DELAY_10TC) 
				begin
					next_state <= AR_BR_CY;  // 
					DELAY_10TC_en <= 0;      // 
				end
			else next_state <=AR_BR_CG;        // 
		end	
		
	AR_BR_CY: //   TRAFFIC LIGHTS A RED, B RED, C YELLOW
		begin 
			TL_A <= 3'b100; //  
			TL_B <= 3'b100; // 
			TL_C <= 3'b010; // 
			DELAY_10TC_en <= 0;  //  
			DELAY_2TC_en <= 1;   // 
			PEDASTRIAN_COMPLETE <= 0; //
			if(DELAY_2TC) 
				begin
					if (PEDASTRIAN_en) 
						begin
							next_state <= PEDASTRIAN; //
							DELAY_2TC_en <= 0;        //
						end
					else 
						begin
							next_state <= AG_BR_CR;  // 
						end
				end
			else next_state <=AR_BR_CY;        // 
		end	
		
	PEDASTRIAN: //   TRAFFIC LIGHTS A RED, B RED, C RED PEDASTRIAN CROSSING
		begin 
			TL_A <= 3'b100; // 
			TL_B <= 3'b100; //  
			TL_C <= 3'b100; //  
			DELAY_10TC_en <= 1;  // 
			DELAY_2TC_en <= 0;   // 
			PEDASTRIAN_COMPLETE <= 0; //
			if(DELAY_10TC) 
				begin
					next_state <= AG_BR_CR;  // 
					DELAY_10TC_en <= 0;        // 
					PEDASTRIAN_COMPLETE <= 1; //
				end
			else begin 
					next_state <= PEDASTRIAN;        // 
				end
		end		
	default: next_state <= AG_BR_CR;   // DEFAULT STATE IS A GREEN, B RED AND C RED
	endcase
end

// COUNTER AND DELAY SETTINGS
always @(posedge clk)  // 
begin
		if (PEDAST_SW) //
			begin
				PEDASTRIAN_en <= 1; //
			end
		if ((PEDASTRIAN_COMPLETE)&&(PEDASTRIAN_en)) //
			begin 
				PEDASTRIAN_en <= 0;  //
			end
		if ((DELAY_2TC_en)|| (DELAY_10TC_en))   //  
			count <=count + 1;                   //  
		if ((count == 2) && (DELAY_2TC_en))     //  
			  begin
				   DELAY_2TC <= 1;               //  
				   DELAY_10TC <= 0;              //  
				   count <= 0;                   //  
			  end 
		else DELAY_2TC <= 0;
		if ((count == 10) && (DELAY_10TC_en)) // 
			  begin
				   DELAY_2TC <= 0;                    // 
				   DELAY_10TC <= 1;                   // 
				   count <= 0;                        // 
			  end
		else DELAY_10TC <= 0;  //
end

endmodule

