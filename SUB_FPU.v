`timescale 1ns / 1ps

  module SUB_FPU(
  input [31:0] A,
  input [31:0] B,
  output reg [31:0] result
);

  reg       signA;
  reg [7:0] exponentA;
  reg [22:0] mantissaA;
  
  reg        signB;
  reg [7:0] exponentB;
  reg [22:0] mantissaB;
  reg [22:0] mantissaB_neg;
  
  reg [7:0] exponent_diff;
  reg [22:0] mantissa_result;
  reg [7:0]   exponent_result;
  reg        sign_result ;
  
  always @* begin
    //  sign, exponent, and mantissa fOR A
    signA     = A[31];
    exponentA = A[30:23];
    mantissaA = A[22:0];

    //  sign, exponent, and mantissa FOR B
    signB     = B[31];
    exponentB = B[30:23];
    mantissaB = B[22:0];

    // Check for special cases 1
    if (exponentA == 8'b11111111)
		 begin
				if (mantissaA[22] == 1'b1) begin
				  // operand1 is QNaN
				  result = A;
				end
				
				else begin
				  // operand1 is SNaN 
				  result = A;
				end
		 end
	 
	 // Check for special cases2
    else if (exponentB == 8'b11111111)
     	 begin
		 
				if (mantissaB[22] == 1'b1) 
				  begin
				  // operand2 is QNaN 
				  result = B;
				end
				
				else 
				  begin
					  // operand2 is SNaN 
					  result = B;
					 end
      end
	 
	 // Check for special cases3
    else if (exponentA == 0 && mantissaA == 0)
    	 begin
      // A is zero
			if (exponentB == 0 && mantissaB == 0)
    			begin
					  // B also is zero
					  result = 32'b0; 
				end
					/*else begin
				  // operand2 is subnormal, infinity, or non-zero
						  if (operand1[31] == operand2[31])
							 result = operand2; // Same sign, result is operand2
						  else
							 result = operand1; // Different signs, result is operand1
				  end*/
      end
	 
	 // Check for special cases4
    else if (exponentB == 0 && mantissaB == 0) begin
      // B is zero, A NOT ZERO cause pervious condition not execute
     
        result = A;    
    end
	 // Check for special cases 5
	 
    
      
		//chek whow has  begger exponent then, shift right the it's manitassa by this value	then calculate new exponent
	 
		if (exponentA > exponentB)
		   begin 
			     exponent_diff = A[30:23] - B[30:23];
				  mantissaB     = mantissaB  >> exponent_diff;
				  exponentB     = exponentB+exponent_diff;
				  exponent_result = exponentB;
				end 
				
			else	
             begin			
					  exponent_diff   = B[30:23] - A[30:23];
					  mantissaA       = mantissaA  >> exponent_diff;
					  exponentA       = exponentA +exponent_diff;
					  exponent_result = exponentA;
			    end	  
	       
   //sub operation
	      
			mantissaB_neg= ~mantissaB + 1;
       
         mantissa_result =  mantissaA + mantissaB_neg ;
		  
		   /* Extracting components of result
        mantissa_result = result_internal[22:0];
        exponent_result = result_internal[30:23];
        sign_result     = result_internal[31];*/
		   sign_result  =signA || signB; 
	    	result ={sign_result ,exponent_result,mantissa_result}; 

end
  
endmodule
