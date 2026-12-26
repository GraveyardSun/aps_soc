module processor_system(
  input  logic        clk_i,
  input  logic        resetn_i,

  // Входы и выходы периферии
  input  logic [5:0] sw_i,       // Переключатели

  output logic [5:0] led_o,      // Светодиоды

  // input  logic        kclk_i,     // Тактирующий сигнал клавиатуры
  // input  logic        kdata_i,    // Сигнал данных клавиатуры

  // output logic [ 6:0] hex_led_o,  // Вывод семисегментных индикаторов
  // output logic [ 7:0] hex_sel_o,  // Селектор семисегментных индикаторов

  input  logic        rx_i,       // Линия приёма по UART
  output logic        tx_o       // Линия передачи по UART

  // output logic [3:0]  vga_r_o,    // Красный канал vga
  // output logic [3:0]  vga_g_o,    // Зелёный канал vga
  // output logic [3:0]  vga_b_o,    // Синий канал vga
  // output logic        vga_hs_o,   // Линия горизонтальной синхронизации vga
  // output logic        vga_vs_o    // Линия вертикальной синхронизации vga
);

  import peripheral_pkg::*;

  logic [31:0] instr;
  logic [31:0] instr_addr;
  logic [31:0] instr_write_addr;
  logic [31:0] instr_write_data;
  logic        instr_write_enable;

  logic [31:0] blstr_data_addr;
  logic [31:0] blstr_data_wdata;
  logic        blstr_data_we;
  logic        core_rst;

  logic        mem_we;
  logic [31:0] mem_wd;
  logic [31:0] addr;
  logic [31:0] mem_addr;
  logic [31:0] mem_rd;
  logic [ 3:0] mem_be;
  logic        mem_ready;

  logic        req;
  logic        mem_req_lsu;
  logic        mem_we_lsu;
  logic [ 3:0] mem_be_lsu;
  logic [31:0] mem_addr_lsu;
  logic [31:0] mem_wd_lsu;
  logic [31:0] mem_rd_lsu;

  logic        core_req;
  logic        core_we;
  logic [ 2:0] core_size;
  logic [31:0] core_addr;
  logic [31:0] core_wd;
  logic [31:0] core_rd;
  logic        stall;
  logic [15:0] irq_req;
  logic [15:0] irq_ret;

  logic sysclk, rst;

  logic [255:0] out;
  logic [ 31:0] sw_rd;
  logic [ 31:0] led_rd;

  logic [ 15:0] led;
  logic [ 15:0] sw;

  assign led_o = { led[5:2], ~led[1:0]};
  assign sw    = ~{ '0, sw_i };

  assign irq_req[15:1] = '0;
  assign out  = 255'd1 << mem_addr[31:24];
  assign addr = { 32'd0, mem_addr[23:0] };

  always_comb begin
    mem_rd_lsu = '0;
    case ( mem_addr[31:24] )
      DMEM_ADDR_HIGH: mem_rd_lsu = mem_rd;
      SW_ADDR_HIGH:   mem_rd_lsu = sw_rd;
      LED_ADDR_HIGH:  mem_rd_lsu = led_rd;
      default: mem_rd_lsu = mem_rd;
    endcase
  end

  always_comb begin
    if ( core_rst ) begin
      req      = blstr_data_we;
      mem_we   = blstr_data_we;
      mem_be   = 4'hf;
      mem_wd   = blstr_data_wdata;
      mem_addr = blstr_data_addr;
    end else begin
      req      = mem_req_lsu;
      mem_we   = mem_we_lsu;
      mem_be   = mem_be_lsu;
      mem_wd   = mem_wd_lsu;
      mem_addr = mem_addr_lsu;
    end
  end

  sys_clk_rst_gen divider
  (
    .ex_clk_i      ( clk_i    ),
    .ex_areset_n_i ( resetn_i ), //~?
    .div_i         ( 5        ),
    .sys_clk_o     ( sysclk   ),
    .sys_reset_o   ( rst      )
  );

  lsu lsu
  (
    .clk_i        ( sysclk       ),
    .rst_i        ( rst          ),
    .core_req_i   ( core_req     ),
    .core_we_i    ( core_we      ),
    .core_size_i  ( core_size    ),
    .core_addr_i  ( core_addr    ),
    .core_wd_i    ( core_wd      ),
    .core_rd_o    ( core_rd      ),
    .core_stall_o ( stall        ),
    .mem_req_o    ( mem_req_lsu  ),
    .mem_we_o     ( mem_we_lsu   ),
    .mem_be_o     ( mem_be_lsu   ),
    .mem_addr_o   ( mem_addr_lsu ),
    .mem_wd_o     ( mem_wd_lsu   ),
    .mem_rd_i     ( mem_rd_lsu   ),
    .mem_ready_i  ( 1'b1         )
  );

  // assign core_rst = '0;

  processor_core core_inst
  (
    .clk_i        ( sysclk     ),
    .rst_i        ( core_rst   ),
    .stall_i      ( stall      ),
    .instr_i      ( instr      ),
    .mem_rd_i     ( core_rd    ),
    .irq_req_i    ( irq_req    ),
    .instr_addr_o ( instr_addr ),
    .mem_addr_o   ( core_addr  ),
    .mem_req_o    ( core_req   ),
    .mem_we_o     ( core_we    ),
    .mem_size_o   ( core_size  ),
    .mem_wd_o     ( core_wd    ),
    .irq_ret_o    ( irq_ret    )
  );

  data_mem data_mem_inst
  (
    .clk_i          ( sysclk       ),
    .mem_req_i      ( out[0] & req ),
    .write_enable_i ( mem_we       ),
    .byte_enable_i  ( mem_be       ),
    .addr_i         ( addr         ),
    .write_data_i   ( mem_wd       ),
    .read_data_o    ( mem_rd       ),
    .ready_o        ( mem_ready    )
  );

  rw_instr_mem rw_instr_mem_inst
  (
    .clk_i          ( sysclk             ),
    .read_addr_i    ( instr_addr         ),
    .read_data_o    ( instr              ),
    .write_addr_i   ( instr_write_addr   ),
    .write_data_i   ( instr_write_data   ),
    .write_enable_i ( instr_write_enable )
  );

  bluster bluster_inst
  (
    .clk_i         ( sysclk             ),
    .rst_i         ( rst                ),
    .rx_i          ( rx_i               ),
    .tx_o          ( tx_o               ),
    .instr_addr_o  ( instr_write_addr   ),
    .instr_wdata_o ( instr_write_data   ),
    .instr_we_o    ( instr_write_enable ),
    .data_addr_o   ( blstr_data_addr    ),
    .data_wdata_o  ( blstr_data_wdata   ),
    .data_we_o     ( blstr_data_we      ),
    .core_reset_o  ( core_rst           )
  );

  sw_sb_ctrl sw_sb_ctrl_inst
  (
    .clk_i               ( sysclk       ),
    .rst_i               ( rst          ),
    .req_i               ( out[1] & req ),
    .write_enable_i      ( mem_we       ),
    .addr_i              ( addr         ),
    .write_data_i        ( mem_wd       ),
    .read_data_o         ( sw_rd        ),
    .interrupt_request_o ( irq_req[0]   ),
    .interrupt_return_i  ( irq_ret      ),
    .sw_i                ( sw           )
  );

  led_sb_ctrl led_sb_ctrl
  (
    .clk_i          ( sysclk       ),
    .rst_i          ( rst          ),
    .req_i          ( out[2] & req ),
    .write_enable_i ( mem_we       ),
    .addr_i         ( addr         ),
    .write_data_i   ( mem_wd       ),
    .read_data_o    ( led_rd       ),
    .led_o          ( led          )
  );

endmodule
