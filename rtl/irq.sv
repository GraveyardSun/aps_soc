module interrupt_controller(
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        exception_i,
  input  logic [15:0] irq_req_i,
  input  logic [15:0] mie_i,
  input  logic        mret_i,

  output logic [15:0] irq_ret_o,
  output logic [31:0] irq_cause_o,
  output logic        irq_o
);

logic exc_h_ff;
logic exc_h_next;
logic irq_h_ff;
logic irq_h_next;
logic irq_ret_i;
logic ready_i;

always_comb begin
  ready_i    = ~( ( exception_i | exc_h_ff ) | irq_h_ff );
  irq_ret_i  = mret_i & ( ~( exception_i | exc_h_ff ) );
  irq_h_next = ~irq_ret_i & ( irq_o | irq_h_ff );
  exc_h_next = ~mret_i & ( exception_i | exc_h_ff );
end

always_ff @(posedge clk_i or posedge rst_i) begin
  if ( rst_i )
    exc_h_ff <= '0;
  else
    exc_h_ff <= exc_h_next;
end

always_ff @(posedge clk_i or posedge rst_i) begin
  if ( rst_i )
    irq_h_ff <= '0;
  else
    irq_h_ff <= irq_h_next;
end

daisy_chain daisy_chain_inst
(
  .clk_i        ( clk_i             ),
  .rst_i        ( rst_i             ),
  .masked_irq_i ( irq_req_i & mie_i ),
  .ready_i      ( ready_i           ),
  .irq_ret_i    ( irq_ret_i         ),
  .irq_ret_o    ( irq_ret_o         ),
  .irq_cause_o  ( irq_cause_o       ),
  .irq_o        ( irq_o             )
);

endmodule