module bluster
(
  input   logic clk_i,
  input   logic rst_i,

  input   logic rx_i,
  output  logic tx_o,

  output logic [31:0] instr_addr_o,
  output logic [31:0] instr_wdata_o,
  output logic        instr_we_o,

  output logic [31:0] data_addr_o,
  output logic [31:0] data_wdata_o,
  output logic        data_we_o,

  output logic core_reset_o
);

import memory_pkg::INSTR_MEM_SIZE_BYTES;
import bluster_pkg::INIT_MSG_SIZE;
import bluster_pkg::FLASH_MSG_SIZE;
import bluster_pkg::ACK_MSG_SIZE;

enum logic [2:0] {
  RCV_NEXT_COMMAND,
  INIT_MSG,
  RCV_SIZE,
  SIZE_ACK,
  FLASH,
  FLASH_ACK,
  FINISH}
state, next_state;

logic        rx_busy, rx_valid, tx_busy, tx_valid;
logic [7:0]  rx_data, tx_data;

logic [5:0]  msg_counter, msg_counter_next;
logic [31:0] size_counter, size_counter_next, flash_counter, flash_counter_next;
logic [3:0] [7:0] flash_size, flash_addr;

logic        send_fin, size_fin, flash_fin, next_round;

logic [31:0] instr_addr_ff;
logic [31:0] instr_wdata_ff;
logic        instr_we_ff;

logic [31:0] data_addr_ff;
logic [31:0] data_wdata_ff;
logic        data_we_ff;

assign send_fin   = (msg_counter    ==  0)  && !tx_busy;
assign size_fin   = (size_counter   ==  0)  && !rx_busy;
assign flash_fin  = (flash_counter  ==  0)  && !rx_busy;
assign next_round = (flash_addr     != '1)  && !rx_busy;

logic [7:0] [7:0] flash_size_ascii, flash_addr_ascii;
// Блок generate позволяет создавать структуры модуля цикличным или условным
// образом. В данном случае, при описании непрерывных присваиваний была
// обнаружена закономерность, позволяющая описать четверки присваиваний в более
// общем виде, который был описан в виде цикла.
// Важно понимать, данный цикл лишь автоматизирует описание присваиваний и во
// время синтеза схемы развернется в четыре четверки непрерывных присваиваний.
genvar i;
generate
  for(i=0; i < 4; i=i+1) begin
    // Данная логика преобразовывает сигналы flash_size и flash_addr,
    // которые представляют собой "сырые" двоичные числа в ASCII-символы[1]

    // Разделяем каждый байт flash_size и flash_addr на два ниббла.
    // Ниббл — это 4 бита. Каждый ниббл можно описать 16-битной цифрой.
    // Если ниббл меньше 10 (4'ha), он описывается цифрами 0-9. Чтобы представить
    // его ascii-кодом, необходимо прибавить к нему число 8'h30
    // (ascii-код символа '0').
    // Если ниббл больше либо равен 10, он описывается буквами a-f. Для его
    // представления в виде ascii-кода, необходимо прибавить число 8'h57
    // (это уменьшенный на 10 ascii-код символа 'a' = 8'h61).
    assign flash_size_ascii[i*2]    = flash_size[i][3:0] < 4'ha ? flash_size[i][3:0] + 8'h30 :
                                                                  flash_size[i][3:0] + 8'h57;
    assign flash_size_ascii[i*2+1]  = flash_size[i][7:4] < 4'ha ? flash_size[i][7:4] + 8'h30 :
                                                                  flash_size[i][7:4] + 8'h57;

    assign flash_addr_ascii[i*2]    = flash_addr[i][3:0] < 4'ha ? flash_addr[i][3:0] + 8'h30 :
                                                                  flash_addr[i][3:0] + 8'h57;
    assign flash_addr_ascii[i*2+1]  = flash_addr[i][7:4] < 4'ha ? flash_addr[i][7:4] + 8'h30 :
                                                                  flash_addr[i][7:4] + 8'h57;
  end
endgenerate

logic [INIT_MSG_SIZE-1:0][7:0] init_msg;
// ascii-код строки "ready for flash starting from 0xflash_addr\n"
assign init_msg = { 8'h72, 8'h65, 8'h61, 8'h64, 8'h79, 8'h20, 8'h66, 8'h6F,
                    8'h72, 8'h20, 8'h66, 8'h6C, 8'h61, 8'h73, 8'h68, 8'h20,
                    8'h73, 8'h74, 8'h61, 8'h72, 8'h74, 8'h69, 8'h6E, 8'h67,
                    8'h20, 8'h66, 8'h72, 8'h6F, 8'h6D, 8'h20, 8'h30, 8'h78,
                    flash_addr_ascii, 8'h0a};

logic [FLASH_MSG_SIZE-1:0][7:0] flash_msg;
//ascii-код строки: "finished write 0xflash_size bytes starting from 0xflash_addr\n"
assign flash_msg = {8'h66, 8'h69, 8'h6E, 8'h69, 8'h73, 8'h68, 8'h65, 8'h64,
                    8'h20, 8'h77, 8'h72, 8'h69, 8'h74, 8'h65, 8'h20, 8'h30,
                    8'h78,      flash_size_ascii,      8'h20, 8'h62, 8'h79,
                    8'h74, 8'h65, 8'h73, 8'h20, 8'h73, 8'h74, 8'h61, 8'h72,
                    8'h74, 8'h69, 8'h6E, 8'h67, 8'h20, 8'h66, 8'h72, 8'h6F,
                    8'h6D, 8'h20, 8'h30, 8'h78,     flash_addr_ascii,
                    8'h0a};

//main FSM logic
always_comb begin
  case ( state )
    RCV_NEXT_COMMAND: next_state = ( size_fin &&  next_round ) ? INIT_MSG : ( size_fin && !next_round ) ? FINISH : RCV_NEXT_COMMAND;
    INIT_MSG: next_state = send_fin  ? RCV_SIZE  : INIT_MSG;
    RCV_SIZE: next_state = size_fin  ? SIZE_ACK  : RCV_SIZE;
    SIZE_ACK: next_state = send_fin  ? FLASH     : SIZE_ACK;
    FLASH   : next_state = flash_fin ? FLASH_ACK : FLASH;
    FLASH_ACK: next_state = send_fin  ? RCV_NEXT_COMMAND : FLASH_ACK;
    default: next_state = state;
  endcase
end

always_ff @ ( posedge clk_i or posedge rst_i )
  if ( rst_i )
    state <= RCV_NEXT_COMMAND;
  else
    state <= next_state;


//size_counter logic
always_comb begin
  size_counter_next = size_counter;
  case ( state )
    RCV_SIZE,
    RCV_NEXT_COMMAND: size_counter_next = rx_valid ? size_counter-1'b1 : size_counter;
    INIT_MSG,
    SIZE_ACK,
    FLASH,
    FLASH_ACK,
    FINISH: size_counter_next = 31'd4;
    default: size_counter_next = size_counter;
  endcase
end

always_ff @ ( posedge clk_i or posedge rst_i )
  if ( rst_i )
    size_counter <= 31'd4;
  else
    size_counter <= size_counter_next;

//flash_counter logic
always_comb begin
  flash_counter_next = flash_counter;
  case ( state )
    RCV_NEXT_COMMAND,
    INIT_MSG,
    RCV_SIZE,
    SIZE_ACK,
    FLASH_ACK,
    FINISH : flash_counter_next = flash_size;
    FLASH  : flash_counter_next = rx_valid ? flash_counter-1'b1 : flash_counter;
    default: flash_counter_next = flash_counter;
  endcase
end

always_ff @ ( posedge clk_i or posedge rst_i )
  if ( rst_i )
    flash_counter <= flash_size;
  else
    flash_counter <= flash_counter_next;

//msg_counter logic
always_comb begin
  msg_counter_next = msg_counter;
  case ( state )
    FLASH:    msg_counter_next = FLASH_MSG_SIZE-1;
    RCV_SIZE: msg_counter_next = ACK_MSG_SIZE-1;
    RCV_NEXT_COMMAND: msg_counter_next = INIT_MSG_SIZE-1;
    FINISH,
    INIT_MSG,
    SIZE_ACK,
    FLASH_ACK: msg_counter_next = tx_valid ? msg_counter-1'b1 : msg_counter;
    default: msg_counter_next = msg_counter;
  endcase
end

always_ff @ ( posedge clk_i or posedge rst_i )
  if ( rst_i )
    msg_counter <= INIT_MSG_SIZE-1;
  else
    msg_counter <= msg_counter_next;

// tx_valid logic
assign tx_valid = ( !tx_busy && ( ( state == INIT_MSG ) || ( state == SIZE_ACK ) || ( state == FLASH_ACK ) ) );

// tx_data logic
assign tx_data = ( state == INIT_MSG ) ? init_msg[msg_counter]
                                       : ( state == SIZE_ACK ) ? flash_size[msg_counter]
                                                               : ( state == FLASH_ACK ) ? flash_msg[msg_counter] : '0;

// instr mem write data register
always_ff @ ( posedge clk_i or posedge rst_i ) begin
  if ( rst_i ) begin
    instr_addr_ff  <= '0;
    instr_wdata_ff <= '0;
    instr_we_ff    <= '0;
  end else if ( ( state == FLASH ) && rx_valid && ( { flash_addr[3], flash_addr[2], flash_addr[1], flash_addr[0] } < INSTR_MEM_SIZE_BYTES ) ) begin
    instr_addr_ff  <= flash_addr + flash_counter - 1'b1;
    instr_wdata_ff <= {instr_wdata_ff[23:0], rx_data};
    instr_we_ff    <= ( state == FLASH ) ? ( flash_counter[1:0] == 2'b01 ) : '0;
  end
end

assign instr_addr_o  = instr_addr_ff;
assign instr_wdata_o = instr_wdata_ff;
assign instr_we_o    = instr_we_ff;

// data mem write data register
always_ff @ ( posedge clk_i or posedge rst_i ) begin
  if ( rst_i ) begin
    data_addr_ff  <= '0;
    data_wdata_ff <= '0;
    data_we_ff    <= '0;
  end else if ( ( state == FLASH ) && rx_valid && ( { flash_addr[3], flash_addr[2], flash_addr[1], flash_addr[0] } >= INSTR_MEM_SIZE_BYTES ) ) begin
    data_addr_ff  <= flash_addr + flash_counter - 1'b1;
    data_wdata_ff <= { data_wdata_ff[23:0], rx_data };
    data_we_ff    <= ( state == FLASH ) ? ( flash_counter[1:0] == 2'b01 ) : '0;
  end
end

assign data_addr_o  = data_addr_ff;
assign data_wdata_o = data_wdata_ff;
assign data_we_o    = data_we_ff;

//flash_size reg
always_ff @ ( posedge clk_i or posedge rst_i )
  if ( rst_i )
    flash_size <= '0;
  else if ( ( state == RCV_SIZE ) && rx_valid )
    flash_size <= { flash_size[2:0], rx_data };

//flash_addr reg
always_ff @ ( posedge clk_i or posedge rst_i )
  if ( rst_i )
    flash_addr <= '0;
  else if ( ( state == RCV_NEXT_COMMAND ) && rx_valid )
    flash_addr <= { flash_addr[2:0], rx_data };

assign core_reset_o = ( state != FINISH ); // (state != FINISH) - не работает по какой то причине ??????

uart_rx rx(
  .clk_i      (clk_i      ),
  .rst_i      (rst_i      ),
  .rx_i       (rx_i       ),
  .busy_o     (rx_busy    ),
  .baudrate_i (17'd115200 ),
  .parity_en_i(1'b1       ),
  .stopbit_i  (2'b1       ),
  .rx_data_o  (rx_data    ),
  .rx_valid_o (rx_valid   )
);

uart_tx tx(
  .clk_i      (clk_i      ),
  .rst_i      (rst_i      ),
  .tx_o       (tx_o       ),
  .busy_o     (tx_busy    ),
  .baudrate_i (17'd115200 ),
  .parity_en_i(1'b1       ),
  .stopbit_i  (2'b1       ),
  .tx_data_i  (tx_data    ),
  .tx_valid_i (tx_valid   )
);

endmodule
