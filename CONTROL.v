
// Define module for the ALU Controller
module CONTROL (input clk, rst,
    input [6:0] opcode,   // Opcode from the instruction
    input [2:0] funct3,   // Function code from the instruction
    input [6:0] funct7,   // Function code from the instruction
    output reg alu_ctrl   // Output control signal for ALU operations
);
    // ALU operations based on opcode, funct3, and funct7
    always @(posedge clk or posedge rst )
    begin
  if (rst)
         alu_ctrl = 3'b000;
            // 0s or any value for reset  
         
  else
        case(opcode)
            // Load and Store instructions
            7'b0000011: alu_ctrl = 3'b000;  // Load word instruction
            7'b0100011: alu_ctrl = 3'b000;  // Store word instruction

            // Floating point instructions (simplified)
            // This assumes basic ALU operations for floating-point numbers
            7'b1000011: //op code for floating point operations
                case(funct7)
                    7'b0000000: alu_ctrl = 3'b001;  // Floating-point add
                    7'b0000100: alu_ctrl = 3'b010;  // Floating-point subtract
                    // Add more cases for other floating-point operations
                    7'b0000101: alu_ctrl = 3'b011;  // Floating-point multiply 
                    7'b0000110: alu_ctrl = 3'b110;  // Floating-point div                
             //  default: alu_ctrl = 3'b000;  // Default case  (when its ready)
                endcase

            default: alu_ctrl = 3'b000;  // Default case for other instructions
        endcase
    end
endmodule


