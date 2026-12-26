module led_sb_ctrl(
/*
    Часть интерфейса модуля, отвечающая за подключение к системной шине
*/
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        req_i,
  input  logic        write_enable_i,
  input  logic [31:0] addr_i,
  input  logic [31:0] write_data_i,
  output logic [31:0] read_data_o,

/*
    Часть интерфейса модуля, отвечающая за подключение к периферии
*/
  output logic [15:0] led_o
);

logic         is_val_addr;
logic         is_mode_addr;
logic         is_rst_addr;
logic         write_req;
logic         read_req;
logic         rst;
logic         val_en;
logic         mode_en;
logic [15:0]  led_val_ff;
logic         mode_val_ff;
logic [31:0]  cntr_ff;
logic [31:0]  rd_ff;

always_comb begin
  is_val_addr  = ( addr_i == 32'h0  );
  is_mode_addr = ( addr_i == 32'h4  );
  is_rst_addr  = ( addr_i == 32'h24 );

  write_req = req_i & write_enable_i;
  read_req  = req_i & ~write_enable_i;

  rst       = rst_i | ( write_req & is_rst_addr & ( write_data_i == 32'd1 ) );

  val_en    = write_req & is_val_addr;
  mode_en   = write_req & is_mode_addr;
end

always_ff @ ( posedge clk_i or posedge rst ) begin
  if ( rst )
    led_val_ff <= '0;
  else if ( val_en )
    led_val_ff <= write_data_i;
  else
    led_val_ff <= led_val_ff;
end

always_ff @ ( posedge clk_i or posedge rst ) begin
  if ( rst )
    mode_val_ff <= '0;
  else if ( mode_en )
    mode_val_ff <= write_data_i[0];
  else
    mode_val_ff <= mode_val_ff;
end

always_ff @ ( posedge clk_i or posedge rst ) begin
  if ( rst )
    cntr_ff <= '0;
  else if ( ~mode_val_ff | ( cntr_ff >= 32'd20_000_000 ) )
    cntr_ff <= '0;
  else if ( mode_val_ff )
    cntr_ff <= cntr_ff + 32'd1;
  else
    cntr_ff <= cntr_ff;
end

always_comb begin
  if ( cntr_ff < 32'd10_000_000 )
    led_o = led_val_ff;
  else
    led_o = 16'd0;
end

always_ff @ ( posedge clk_i or posedge rst ) begin
  if ( rst )
    rd_ff <= '0;
  else if ( read_req & ( is_val_addr | is_mode_addr ) )
    rd_ff = is_val_addr ? { 16'd0, led_val_ff } : { 31'd0, mode_val_ff };
  else
    rd_ff <= rd_ff;
end

assign read_data_o = rd_ff;

endmodule