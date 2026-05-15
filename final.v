
`timescale 1ns / 1ps

module final

(

input  wire  [31:0]A,
input  wire  [31:0]B,
input  wire  [2:0] conttrol_signal,
output reg  [31:0]Result

);

reg [7:0]exponent_A;
reg [7:0]exponent_B;
reg [22:0]mantassia_A;
reg [22:0]mantassia_B;
reg [31:0]comp_result;
reg [23:0]comb;
reg [23:0]add_sh;
reg [7:0]expo;

reg [7:0]Dif_EXP ;
reg [24:0]add_mant;
reg [47:0]multi_mant;
reg [23:0]div_mant;
reg [7:0]EXP ;
reg [22:0]MANTASSIA ;
reg SIGN ;

integer i;
integer k = 22;
integer sh;
integer sh_add;


// floating point unit

always @(*)
begin

//start addition
if(  conttrol_signal == 3'b000)
begin
 if(B == 32'b0 && A == 32'b0 )
 begin
  exponent_A   <= 8'b0;
  exponent_B   <= 8'b0;
  mantassia_A  <= 8'b0;
  mantassia_B  <= 8'b0;
 end
 //4*/
 else
 begin
  exponent_A   <= A[30:23] - 7'b1111111;
  exponent_B   <= B[30:23] - 7'b1111111;
  mantassia_A  <= A[22:0];
  mantassia_B  <= B[22:0];
  if( exponent_A > exponent_B )
  begin
   Dif_EXP <= exponent_A - exponent_B;
	comb <= {1'b1 ,mantassia_B};
	sh_add = Dif_EXP;
	add_sh <= comb >> sh_add;
	expo <= exponent_A + 7'b1111111;
	add_mant <= (add_sh + {1'b1 ,mantassia_A});
  end
  else if(exponent_B > exponent_A)
  begin
   Dif_EXP <= exponent_B - exponent_A;
	comb <= {1'b1 ,mantassia_A};
	sh_add = Dif_EXP;
	add_sh <= comb >> sh_add;
	expo <= exponent_B + 7'b1111111;
	add_mant <= (add_sh + {1'b1 ,mantassia_B});
  end
  else
  begin
   EXP <= exponent_B;
	add_mant <= ({1'b1 ,mantassia_A} + {1'b1 ,mantassia_B});
  end
  
 end
end
  
//end addition

//start subraction=======================================================
else if(  conttrol_signal == 3'b001)
begin
 if(B == 32'b0 && A == 32'b0 )
 begin
  exponent_A   <= 8'b0;
  exponent_B   <= 8'b0;
  mantassia_A  <= 8'b0;
  mantassia_B  <= 8'b0;
 end
 else
 begin
  exponent_A   <= A[30:23] - 7'b1111111;
  exponent_B   <= B[30:23] - 7'b1111111;
  mantassia_A  <= A[22:0];
  mantassia_B  <= B[22:0];
  //exponent
   if( exponent_A > exponent_B )
  begin
   Dif_EXP <= exponent_A - exponent_B;
	comb <= {1'b1 ,mantassia_B};
	sh_add = Dif_EXP;
	add_sh <= comb >> sh_add;
	expo <= exponent_A + 7'b1111111;
	SIGN <= 0;
	add_mant <= ({1'b1 ,mantassia_A} - add_sh);
	
  end
  else if(exponent_B > exponent_A)
  begin
   Dif_EXP <= exponent_B - exponent_A;
	comb<= {1'b1 ,mantassia_A};
	sh_add = Dif_EXP;
	add_sh <= comb >> sh_add;
	expo <= exponent_B + 7'b1111111;
	SIGN <= 1;
	add_mant <= (add_sh - {1'b1 ,mantassia_B});
  end
  else
  begin
   EXP <= exponent_B + 7'b1111111;
	add_mant <= ({1'b1 ,mantassia_A} - {1'b1 ,mantassia_B});
  end
 end
end
  
//end subraction


// start multiplication-----------------------------------
else if ( conttrol_signal == 3'b011)
 begin
  if(A == 32'b0 || B == 32'b0 ) 
  begin //beg2
   exponent_A  <= 8'b0;
   exponent_B  <= 8'b0;
   mantassia_A <= 23'b0;
   mantassia_B <= 23'b0;
  end //end2
  else
  begin
   exponent_A   <= A[30:23] - 7'b1111111;
   exponent_B   <= B[30:23] - 7'b1111111;
   mantassia_A  <= A[22:0];
   mantassia_B  <= B[22:0];
	multi_mant <= ({1'b1 ,mantassia_A} * {1'b1 ,mantassia_B});
  end
 end 
// end multiplication---------------------------------------------

 //   *********************************************
 
// start division-------------------------------------------------
else if ( conttrol_signal == 3'b010)
 begin
  if(A == 32'b0 || B == 32'b0 )
  begin
   exponent_A  <= 8'b0;
   exponent_B  <= 8'b0;
   mantassia_A <= 23'b0;
   mantassia_B <= 23'b0;
  end
  else
  begin
   exponent_A   <= A[30:23] - 7'b1111111;
   exponent_B   <= B[30:23] - 7'b1111111;
   mantassia_A  <= A[22:0];
   mantassia_B  <= B[22:0];
	
	div_mant <= {1'b1 ,mantassia_A} / {1'b1 ,mantassia_B};
  end
 end 
// end division-----------------------------------------------------

// *********************************************************

// start comparision-----------------------------------------------------------
else if ( conttrol_signal == 3'b101)
 begin
  if(A[31] > B[31])
  begin
    comp_result <= 32'b0;
  end
  else if( A[31] == B[31])
  begin
	if(A[30:0] > B[30:0]) 
	begin
	 comp_result <= 32'b1;
	end
	else if (A[30:0] == B[30:0])
	begin
	 comp_result <= 32'b11;
	end
	else
	begin
	comp_result <= 32'b0;
	end
  end
  else
  begin
   comp_result <= 32'b1;
  end
 end
 // end comparison-------------------------------------------------------------
end
// end arthimatic------------------------------------------------------------

//end

  




//assign SIGN = A[31] ^ B[31];


always @(*)
begin

// mantassia in case addition--
if(conttrol_signal == 3'b000)
begin
 if(add_mant[24] == 0)
 begin
  MANTASSIA <= add_mant[22:0];
  EXP <= expo ;
 end
 else
 begin
  MANTASSIA <= add_mant[23:0];
  EXP <= expo +1;
 end
end

// mantassia in case subtraction--
else  if(conttrol_signal == 3'b001)
begin
 if(add_mant[24] == 0)
 begin
  MANTASSIA <= add_mant[22:0];
  EXP <= expo ;
 end
 else
 begin
  MANTASSIA <= add_mant[23:0];
  EXP <= expo +1;
 end
end

// mantassia in case multiplication--
else if (conttrol_signal == 3'b011)
begin
 if(multi_mant[24] == 1)
  begin
    MANTASSIA <= multi_mant[46:24] + 1;
	 EXP  <= exponent_A + exponent_B  + 7'b1111111 + 1;
  end
 else
  begin
    MANTASSIA <= multi_mant[46:24];
	 EXP  <= exponent_A + exponent_B  + 7'b1111111 + 1;
  end 
end 
// end-----------------------------

//*************************************

// mantassia in case division-------
else if ( conttrol_signal == 3'b010)
begin
 if( A == 0)
 begin
  Result <= 0;
 end
 else
 begin
  MANTASSIA <= div_mant[22:0];
  EXP  <= exponent_A - exponent_B  + 7'b1111111 ;
 end  
end
// end ---------------------------------- 

 
end






//Normalization
always @(*)
begin

 for(i =22; i >= 0; i=i-1)
 begin//for
 
  if(MANTASSIA[i] == 1 )
  begin // bf
	if (k >= i)
	begin
	  k = 23-i;
	  sh =k;
	 end
	 else
	 begin
	  k = k;
	 end
	end
	
	else
	begin
	 sh =0;
	end
  end //for
  
end


//============================== normalization ======================

always @(*)
begin

 if(MANTASSIA[22] == 1)
  begin
   MANTASSIA <= MANTASSIA << sh;
	EXP <= EXP + sh;
  end
 else
  begin
   MANTASSIA <= MANTASSIA;
	EXP <= EXP;
  end
 end

// ===================================================================


// *****************signed number******************
always @(*)
begin

if ( conttrol_signal == 3'b000)
begin
 if(A[31] > B[31])
  begin
   if( mantassia_A > mantassia_B)
	begin
	 SIGN <= A[31]; 
	end
	else
	begin
	 SIGN <= B[31];
	end
  end 
  else if(A[31] < B[31])//============================
   begin
   if( mantassia_A > mantassia_B)
	begin
	 SIGN <= A[31]; 
	end
	else
	begin
	 SIGN <= B[31];
	end
  end /////=====================================================
  //3
  else
  begin
   SIGN <= B[31];
  end
 end
  
else if(conttrol_signal == 3'b001)
 
 begin
  if((A[31] > B[31]) || (A[31] < B[31]) )
  begin
   SIGN <= A[31];
  end
  else if((A[31] == 1) && (B[31]==1))
   begin
   if( mantassia_A > mantassia_B)
	begin
	 SIGN <= 1; 
	end
	else
	begin
	 SIGN <= 0;
	end
  end
  else
  begin
   SIGN <= B[31];
  end  
 end //end sign sub
 
 else
 begin
  SIGN = A[31] ^ B[31];
 end
 
end //always
  


//************************************* result *********************************
always @(*)
begin
if(conttrol_signal == 3'b101)
begin
  Result <= comp_result;
 end
 else
 begin
	Result <= {SIGN,EXP,MANTASSIA};
  end
end



endmodule

 
