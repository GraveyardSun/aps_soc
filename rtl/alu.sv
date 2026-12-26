module alu (
  input  logic [31:0]  a_i,
  input  logic [31:0]  b_i,
  input  logic [4:0]   alu_op_i,
  output logic         flag_o,
  output logic [31:0]  result_o
);

  import alu_opcodes_pkg::*;    // импорт параметров, содержащих
                                // коды операций для АЛУ

  logic [31:0] a;
  logic [31:0] b;
  logic [31:0] sum;

  fulladder32 fulladder32_inst
  (
    .a_i     ( a   ),
    .b_i     ( b   ),
    .carry_i ( '0  ),
    .sum_o   ( sum )
  );

  always_comb begin
    result_o = '0;
    flag_o   = '0;

    case (alu_op_i)
      ALU_ADD: begin
        a = a_i;
        b = b_i;
        result_o = sum;
      end
      ALU_SUB: result_o = a_i - b_i;
      ALU_XOR: result_o = a_i ^ b_i;
      ALU_OR:  result_o = a_i | b_i;
      ALU_AND: result_o = a_i & b_i;
      ALU_SRA: result_o = (signed'(a_i) >>> b_i[4:0]);
      ALU_SRL: result_o = (a_i >> b_i[4:0]);
      ALU_SLL: result_o = (a_i << b_i[4:0]);
      ALU_LTS: flag_o = signed'(a_i) < signed'(b_i);
      ALU_LTU: flag_o = a_i < b_i;
      ALU_GES: flag_o = (signed'(a_i) >= signed'(b_i));
      ALU_GEU: flag_o = (a_i >= b_i);
      ALU_EQ:  flag_o = (a_i == b_i);
      ALU_NE:  flag_o = (a_i != b_i);
      ALU_SLTS: result_o = signed'(a_i) < signed'(b_i);
      ALU_SLTU: result_o = a_i < b_i;
      default: begin
        result_o = '0;
        flag_o   = '0;
      end
    endcase
  end

endmodule