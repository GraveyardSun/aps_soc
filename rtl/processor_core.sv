module processor_core (
  input  logic        clk_i,
  input  logic        rst_i,

  input  logic        stall_i,
  input  logic [31:0] instr_i,
  input  logic [31:0] mem_rd_i,
  input  logic [15:0] irq_req_i,

  output logic [31:0] instr_addr_o,
  output logic [31:0] mem_addr_o,
  output logic [ 2:0] mem_size_o,
  output logic        mem_req_o,
  output logic        mem_we_o,
  output logic [31:0] mem_wd_o,
  output logic [15:0] irq_ret_o
);

  logic [31:0] imm_i;
  logic [31:0] imm_u;
  logic [31:0] imm_s;
  logic [31:0] imm_b;
  logic [31:0] imm_j;
  logic [31:0] imm_z;

  //pc
  logic [31:0] pc_ff;
  logic [31:0] pc_next;

  // decoder
  logic [1:0]  a_sel;
  logic [2:0]  b_sel;
  logic [4:0]  alu_op;
  logic        gpr_we;
  logic [1:0]  wb_sel;
  logic        branch;
  logic        jal;
  logic        jalr;
  logic        mem_req;
  logic        mem_we;

  // register_file
  logic [31:0] rd1;
  logic [31:0] rd2;
  logic [4:0]  ra1;
  logic [4:0]  ra2;
  logic [4:0]  wa;
  logic [31:0] wb_data;
  logic        write_enable;

  // alu
  logic [31:0] a;
  logic [31:0] b;
  logic [31:0] alu_result;
  logic        flag;

  // csr and irq
  logic        ill_instr;
  logic        irq;
  logic [31:0] csr_wd;
  logic [31:0] mie;
  logic        mret;
  logic        trap;
  logic [31:0] irq_cause;
  logic [31:0] mepc;
  logic [31:0] mtvec;
  logic [2:0]  csr_op;
  logic        csr_we;
  logic [31:0] mcause;

  //-------------------------------------------

  assign ra1 = instr_i[19:15];
  assign ra2 = instr_i[24:20];
  assign wa  = instr_i[11:7];

  assign imm_i = { { 20{ instr_i[31] } }, instr_i[31:20] };
  assign imm_u = { instr_i[31:12], { 12{ 1'b0 }} };
  assign imm_s = { { 20{ instr_i[31] } }, instr_i[31:25], instr_i[11:7] };
  assign imm_b = { { 19{ instr_i[31] } }, instr_i[31], instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0 };
  assign imm_j = { { 11{ instr_i[31] } }, instr_i[31], instr_i[19:12], instr_i[20], instr_i[30:21], 1'b0 };
  assign imm_z = { { 27{ 1'b0 } }, instr_i[19:15] };

  //pc
  assign instr_addr_o = pc_ff;

  logic [31:0] rd1_sum_imm_i;

  always_comb begin
    rd1_sum_imm_i = rd1 + imm_i;

    if ( mret )
      pc_next = mepc;
    else begin
      if ( trap )
        pc_next = mtvec;
      else begin
        if ( jalr )
          pc_next = { rd1_sum_imm_i[31:1], 1'b0 };
        else
          pc_next = pc_ff + ( ( jal | ( flag & branch ) ) ? ( branch ? imm_b : imm_j ) : 32'd4 );
      end
    end
  end

  always_ff @ ( posedge clk_i or posedge rst_i) begin
    if ( rst_i )
      pc_ff <= '0;
    else begin
      if ( ~stall_i | trap )
        pc_ff <= pc_next;
    end
  end

  // decoder

  assign write_enable = gpr_we & ~( stall_i | trap );
  assign trap = ill_instr | irq;
  assign mem_req_o = ~trap & mem_req;
  assign mem_we_o  = ~trap & mem_we;

  decoder decoder_inst
  (
    .fetched_instr_i ( instr_i    ),
    .a_sel_o         ( a_sel      ),
    .b_sel_o         ( b_sel      ),
    .alu_op_o        ( alu_op     ),
    .csr_op_o        ( csr_op     ),
    .csr_we_o        ( csr_we     ),
    .mem_req_o       ( mem_req    ),
    .mem_we_o        ( mem_we     ),
    .mem_size_o      ( mem_size_o ),
    .gpr_we_o        ( gpr_we     ),
    .wb_sel_o        ( wb_sel     ),
    .illegal_instr_o ( ill_instr  ),
    .branch_o        ( branch     ),
    .jal_o           ( jal        ),
    .jalr_o          ( jalr       ),
    .mret_o          ( mret       )
  );

  register_file register_file_inst
  (
    .clk_i          ( clk_i        ),
    .write_enable_i ( write_enable ),
    .write_addr_i   ( wa           ),
    .read_addr1_i   ( ra1          ),
    .read_addr2_i   ( ra2          ),
    .write_data_i   ( wb_data      ),
    .read_data1_o   ( rd1          ),
    .read_data2_o   ( rd2          )
  );

  //alu
  always_comb begin
    mem_addr_o = alu_result;
    mem_wd_o = rd2;

    case ( a_sel )
      2'd0: a = rd1;
      2'd1: a = pc_ff;
      2'd2: a = '0;
    endcase

    case ( b_sel )
      3'd0: b = rd2;
      3'd1: b = imm_i;
      3'd2: b = imm_u;
      3'd3: b = imm_s;
      3'd4: b = 32'd4;
    endcase

    case ( wb_sel )
      2'd0: wb_data = alu_result;
      2'd1: wb_data = mem_rd_i;
      2'd2: wb_data = csr_wd;
    endcase
  end

  alu alu_inst
  (
    .a_i      ( a          ),
    .b_i      ( b          ),
    .alu_op_i ( alu_op     ),
    .flag_o   ( flag       ),
    .result_o ( alu_result )
  );

  // irq and csr

  assign mcause = ill_instr ? 32'h0000_0002 : irq_cause;

  csr_controller csr_controller
  (
    .clk_i          ( clk_i          ),
    .rst_i          ( rst_i          ),
    .trap_i         ( trap           ),
    .opcode_i       ( csr_op         ),
    .addr_i         ( instr_i[31:20] ),
    .pc_i           ( pc_ff          ),
    .mcause_i       ( mcause         ),
    .rs1_data_i     ( rd1            ),
    .imm_data_i     ( imm_z          ),
    .write_enable_i ( csr_we         ),
    .read_data_o    ( csr_wd         ),
    .mie_o          ( mie            ),
    .mepc_o         ( mepc           ),
    .mtvec_o        ( mtvec          )
  );

  interrupt_controller interrupt_controller
  (
    .clk_i       ( clk_i     ),
    .rst_i       ( rst_i     ),
    .exception_i ( ill_instr ),
    .irq_req_i   ( irq_req_i ),
    .mie_i       ( mie[31:16] ),
    .mret_i      ( mret      ),
    .irq_ret_o   ( irq_ret_o ),
    .irq_cause_o ( irq_cause ),
    .irq_o       ( irq       )
  );


endmodule