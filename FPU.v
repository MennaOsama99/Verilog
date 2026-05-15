module FPU(input [31:0]f, 
output snan, qnan, infiniity, zero , normal, subnormal  );

wire exp_one , exp_zero , sig_zero ;
assign exp_one = &f[30:23];  //reduction operator
assign exp_zero = ~|f[30:23]; //nor =1 if all zeros 
assign sig_zero = ~|f[22:0]  ;  // significant or mantissa 

assign snan = exp_one &~f[23] &~ sig_zero  ; //signaling 
assign qnan = exp_one & f[23]    ; // quite not a number 
assign zero = exp_zero & sig_zero ;
assign infinity = exp_one & sig_zero ;
assign subnormal= exp_zero &~ sig_zero ;
assign normal   = ~exp_one & ~exp_zero ;


endmodule
