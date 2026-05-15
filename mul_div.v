module mul_div (
    input wire [31:0] operand_a,
    input wire [31:0] operand_b,
    input wire op_code, // 0 for multiplication, 1 for division
    output reg [39:0] result,
    output reg zero_flag, // Output flag indicating if result is zero
    output reg overflow_flag // Output flag indicating overflow condition
);

 reg [7:0] exp_a; 
	reg [7:0] exp_b;
	reg [15:0] exp_result;

        reg [22:0] mantissa_a, mantissa_b, mantissa_result;

    always @(*)
    begin
        // Extracting components for operands based on IEEE 754 standard
       

        exp_a = operand_a[30:23];
        exp_b = operand_b[30:23];
        mantissa_a = 1/2^(operand_a[22:0]);
        mantissa_b =1/2^(operand_b[22:0]);

        // Operations
        if (op_code == 0) begin // Multiplication
            exp_result = exp_a + exp_b - 127; // Adjust exponent
            mantissa_result = mantissa_a * mantissa_b; // Multiply mantissas
		end 
            // Normalize result
            if (mantissa_result[23] == 1) begin
                mantissa_result = mantissa_result >> 1;
                exp_result = exp_result + 1;
            

            // Check for overflow (result too large for single precision)
            overflow_flag = (exp_result > 254) ? 1 : 0;

            // Assemble result
            result = {exp_result[30:23], mantissa_result[22:0]};
        end
        else begin // Division
            // Perform division operation (simplified for example)
            // Division in floating-point requires more complex logic
            if (mantissa_b != 0) begin
                exp_result = exp_a - exp_b + 127; // Adjust exponent
                mantissa_result = mantissa_a / mantissa_b; // Divide mantissas

                // Assemble result
                result = {exp_result, mantissa_result[22:0]};
		end
             else begin
                // Division by zero case
                result = 32'hFFFFFFFF; // Set result to NaN or infinity as per IEEE 754
            end
        

        // Check if result is zero
        zero_flag = (result == 32'h00000000) ? 1 : 0;
    end
end 
endmodule

