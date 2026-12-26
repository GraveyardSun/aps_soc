module microphase_wrapper (
  input  logic       clk_i,
  input  logic       resetn_i,

  // Входы и выходы периферии
  input  logic [1:0] sw_i,       // Переключатели
  output logic [1:0] led_o,      // Светодиоды
  input  logic [3:0] gpio_i,
  output logic [3:0] gpio_o,
  input  logic       rx_i,       // Линия приёма по UART
  output logic       tx_o        // Линия передачи по UART
);

logic [5:0] led;
logic [5:0] sw;

assign led = { gpio_o, led_o };
assign sw  = { gpio_i, sw_i  };

processor_system processor_system_inst (
  .clk_i    ( clk_i    ),
  .resetn_i ( resetn_i ),
  .sw_i     ( sw       ),
  .led_o    ( led      ),
  .rx_i     ( rx_i     ),
  .tx_o     ( tx_o     )
);



endmodule
