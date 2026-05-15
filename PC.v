
module PC( 
input wire clk,rst,
input 	wire 	[31:0]d ,
output 	reg 	[31:0]q 
);

always @(posedge clk or negedge rst)
begin
	if(!rst)
	begin
		q <= 32'd0 ;
	end
	else
	begin
		q <= d ;
	end
end




endmodule