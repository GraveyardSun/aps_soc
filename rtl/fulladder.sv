module fulladder
(
  input  logic a_i,
  input  logic b_i,
  input  logic carry_i,
  output logic sum_o,
  output logic carry_o
);

  logic half_sum;
  logic carry_1;
  logic carry_2;

  halfadder halfadder_inst_1
  (
    .a_i     ( a_i      ),
    .b_i     ( b_i      ),
    .sum_o   ( half_sum ),
    .carry_o ( carry_1  )
  );

  halfadder halfadder_inst_2
  (
    .a_i     ( half_sum ),
    .b_i     ( carry_i  ),
    .sum_o   ( sum_o    ),
    .carry_o ( carry_2  )
  );

  assign carry_o = carry_1 | carry_2;

endmodule