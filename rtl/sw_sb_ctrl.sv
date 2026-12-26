module sw_sb_ctrl(
/*
    Часть интерфейса модуля, отвечающая за подключение к системной шине
*/
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        req_i,
  input  logic        write_enable_i,
  input  logic [31:0] addr_i,
  input  logic [31:0] write_data_i,  // не используется, добавлен для
                                     // совместимости с системной шиной
  output logic [31:0] read_data_o,

/*
    Часть интерфейса модуля, отвечающая за отправку запросов на прерывание
    процессорного ядра
*/

  output logic        interrupt_request_o,
  input  logic        interrupt_return_i,

/*
    Часть интерфейса модуля, отвечающая за подключение к периферии
*/
  input logic [15:0]  sw_i
);

logic        read_req;
logic        is_val_addr;
logic [15:0] sw_ff;
logic [15:0] rd_ff;
logic        irq_ff;

assign is_val_addr = ( addr_i == 32'h0 );
assign read_req    = req_i & ~write_enable_i;


always_ff @ ( posedge clk_i or posedge rst_i ) begin
  if ( rst_i )
    sw_ff <= '0;
  else if ( sw_ff != sw_i )
    sw_ff  <= sw_i;
  else
    sw_ff <= sw_ff;
end

always_ff @(posedge clk_i or posedge rst_i) begin
  if ( rst_i | interrupt_return_i )
    irq_ff <= '0;
  else if ( sw_ff != sw_i )
    irq_ff <= '1;
  else
    irq_ff <= irq_ff;
end

always_ff @ ( posedge clk_i or posedge rst_i ) begin
  if ( rst_i )
    rd_ff <= '0;
  else if ( is_val_addr & read_req )
    rd_ff <= { 32'd0, sw_ff };
  else
    rd_ff <= rd_ff;
end

assign interrupt_request_o = irq_ff;
assign read_data_o = rd_ff;

endmodule