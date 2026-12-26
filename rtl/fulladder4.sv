module fulladder4(
  input  logic [3:0] a_i,
  input  logic [3:0] b_i,
  input  logic       carry_i,
  output logic [3:0] sum_o,
  output logic       carry_o
);

  logic carry_0;

  fulladder fulladder_inst_0
  (
    .a_i     ( a_i[0]   ),
    .b_i     ( b_i[0]   ),
    .carry_i ( carry_i  ),
    .sum_o   ( sum_o[0] ),
    .carry_o ( carry_0  )
  );

  logic carry_1;

  fulladder fulladder_inst_1
  (
    .a_i     ( a_i[1]   ),
    .b_i     ( b_i[1]   ),
    .carry_i ( carry_0  ),
    .sum_o   ( sum_o[1] ),
    .carry_o ( carry_1  )
  );

  logic carry_2;

  fulladder fulladder_inst_2
  (
    .a_i     ( a_i[2]   ),
    .b_i     ( b_i[2]   ),
    .carry_i ( carry_1  ),
    .sum_o   ( sum_o[2] ),
    .carry_o ( carry_2  )
  );

  fulladder fulladder_inst_3
  (
    .a_i     ( a_i[3]  ),
    .b_i     ( b_i[3]  ),
    .carry_i ( carry_2 ),
    .sum_o   ( sum_o[3] ),
    .carry_o ( carry_o  )
  );

endmodule