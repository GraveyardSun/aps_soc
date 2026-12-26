module decoder (
  input  logic [31:0]  fetched_instr_i,
  output logic [1:0]   a_sel_o,
  output logic [2:0]   b_sel_o,
  output logic [4:0]   alu_op_o,
  output logic [2:0]   csr_op_o,
  output logic         csr_we_o,
  output logic         mem_req_o,
  output logic         mem_we_o,
  output logic [2:0]   mem_size_o,
  output logic         gpr_we_o,
  output logic [1:0]   wb_sel_o,
  output logic         illegal_instr_o,
  output logic         branch_o,
  output logic         jal_o,
  output logic         jalr_o,
  output logic         mret_o
);
  import decoder_pkg::*;

  logic [4:0] opcode;
  logic [2:0] func3;
  logic [6:0] func7;

  assign opcode = fetched_instr_i[6:2];
  assign func3  = fetched_instr_i[14:12];
  assign func7  = fetched_instr_i[31:25];

  always_comb begin
    illegal_instr_o = '0;
    a_sel_o         = OP_A_RS1;
    b_sel_o         = OP_B_RS2;
    alu_op_o        = ALU_ADD;
    csr_op_o        = CSR_RW;
    csr_we_o        = '0;
    mem_req_o       = '0;
    mem_we_o        = '0;
    mem_size_o      = LDST_H;
    gpr_we_o        = '0;
    wb_sel_o        = WB_EX_RESULT;
    branch_o        = '0;
    jal_o           = '0;
    jalr_o          = '0;
    mret_o          = '0;
    if ( fetched_instr_i[1:0] == 2'b11 ) begin
      case ( opcode )
        LOAD_OPCODE: begin
          wb_sel_o  = WB_LSU_DATA;
          b_sel_o   = OP_B_IMM_I;

          case ( func3 )
            3'h0: begin
              mem_size_o = LDST_B;
              gpr_we_o  = '1;
              mem_req_o = '1;
            end
            3'h1: begin
              mem_size_o = LDST_H;
              gpr_we_o  = '1;
              mem_req_o = '1;
            end
            3'h2: begin
              mem_size_o = LDST_W;
              gpr_we_o  = '1;
              mem_req_o = '1;
            end
            3'h4: begin
              mem_size_o = LDST_BU;
              gpr_we_o  = '1;
              mem_req_o = '1;
            end
            3'h5: begin
              mem_size_o = LDST_HU;
              gpr_we_o  = '1;
              mem_req_o = '1;
            end

            default: illegal_instr_o = '1;
          endcase
        end

        MISC_MEM_OPCODE: begin
          if ( func3 != 3'h0 )
            illegal_instr_o = '1;
        end

        OP_IMM_OPCODE: begin
          b_sel_o  = OP_B_IMM_I;
          case ( func3 )
            3'h0: begin
              alu_op_o = ALU_ADD;
              gpr_we_o = '1;
            end
            3'h4: begin
              alu_op_o = ALU_XOR;
              gpr_we_o = '1;
            end
            3'h6: begin
              alu_op_o = ALU_OR;
              gpr_we_o = '1;
            end
            3'h7: begin
              alu_op_o = ALU_AND;
              gpr_we_o = '1;
            end
            3'h1: begin
              if ( func7 == 7'h00 ) begin
                alu_op_o = ALU_SLL;
                gpr_we_o = '1;
              end else
                illegal_instr_o = '1;
            end
            3'h5: begin
              if ( func7 == 7'h00 ) begin
                alu_op_o = ALU_SRL;
                gpr_we_o = '1;
              end else if ( func7 == 7'h20 ) begin
                alu_op_o = ALU_SRA;
                gpr_we_o = '1;
              end else
                illegal_instr_o = '1;
            end
            3'h2: begin
              alu_op_o = ALU_SLTS;
              gpr_we_o = '1;
            end
            3'h3: begin
              alu_op_o = ALU_SLTU;
              gpr_we_o = '1;
            end
            default: illegal_instr_o = '1;
          endcase
        end

        AUIPC_OPCODE: begin
          gpr_we_o = '1;
          a_sel_o  = OP_A_CURR_PC;
          b_sel_o  = OP_B_IMM_U;
        end

        STORE_OPCODE: begin
          b_sel_o   = OP_B_IMM_S;

          case ( func3 )
            3'h0: begin
              mem_size_o = LDST_B;
              mem_we_o  = '1;
              mem_req_o = '1;
            end
            3'h1: begin
              mem_size_o = LDST_H;
              mem_we_o  = '1;
              mem_req_o = '1;
            end
            3'h2: begin
              mem_size_o = LDST_W;
              mem_we_o  = '1;
              mem_req_o = '1;
            end

            default: illegal_instr_o = '1;
          endcase
        end

        OP_OPCODE: begin
          a_sel_o  = OP_A_RS1;
          b_sel_o  = OP_B_RS2;
          case ( func7 )
            7'h00: begin
              case ( func3 )
                3'h0: begin
                  alu_op_o = ALU_ADD;
                  gpr_we_o = '1;
                end
                3'h4: begin
                  alu_op_o = ALU_XOR;
                  gpr_we_o = '1;
                end
                3'h6: begin
                  alu_op_o = ALU_OR;
                  gpr_we_o = '1;
                end
                3'h7: begin
                  alu_op_o = ALU_AND;
                  gpr_we_o = '1;
                end
                3'h1: begin
                  alu_op_o = ALU_SLL;
                  gpr_we_o = '1;
                end
                3'h5: begin
                  alu_op_o = ALU_SRL;
                  gpr_we_o = '1;
                end
                3'h2: begin
                  alu_op_o = ALU_SLTS;
                  gpr_we_o = '1;
                end
                3'h3: begin
                  alu_op_o = ALU_SLTU;
                  gpr_we_o = '1;
                end
                default: illegal_instr_o = '1;
              endcase
            end

            7'h20: begin
              case ( func3 )
                3'h0: begin
                  alu_op_o = ALU_SUB;
                  gpr_we_o = '1;
                end
                3'h5: begin
                  alu_op_o = ALU_SRA;
                  gpr_we_o = '1;
                end
                default: illegal_instr_o = '1;
              endcase
            end

            default: illegal_instr_o = '1;
          endcase
        end

        LUI_OPCODE: begin
          gpr_we_o = '1;
          a_sel_o  = OP_A_ZERO;
          b_sel_o  = OP_B_IMM_U;
        end

        BRANCH_OPCODE: begin
          case ( func3 )
            3'h0: begin
              alu_op_o = ALU_EQ;
              branch_o = '1;
            end
            3'h1: begin
              alu_op_o = ALU_NE;
              branch_o = '1;
            end
            3'h4: begin
              alu_op_o = ALU_LTS;
              branch_o = '1;
            end
            3'h5: begin
              alu_op_o = ALU_GES;
              branch_o = '1;
            end
            3'h6: begin
              alu_op_o = ALU_LTU;
              branch_o = '1;
            end
            3'h7: begin
              alu_op_o = ALU_GEU;
              branch_o = '1;
            end
            default: illegal_instr_o = '1;
          endcase
        end

        JALR_OPCODE: begin
          if ( func3 == 3'h0 ) begin
            gpr_we_o = '1;
            a_sel_o  = OP_A_CURR_PC;
            b_sel_o  = OP_B_INCR;
            jalr_o   = '1;
          end else
            illegal_instr_o = '1;
        end

        JAL_OPCODE: begin
          gpr_we_o = '1;
          a_sel_o  = OP_A_CURR_PC;
          b_sel_o  = OP_B_INCR;
          jal_o    = '1;
        end

        SYSTEM_OPCODE: begin
          if ( func3 == 3'h0 ) begin
            if ( fetched_instr_i == MRET )
              mret_o = '1;
            else
              illegal_instr_o = '1;
          end else begin
            wb_sel_o = WB_CSR_DATA;
            case ( func3 )
              3'h1: begin
                csr_op_o = CSR_RW;
                gpr_we_o = '1;
                csr_we_o = '1;
              end
              3'h2: begin
                csr_op_o = CSR_RS;
                gpr_we_o = '1;
                csr_we_o = '1;
              end
              3'h3: begin
                csr_op_o = CSR_RC;
                gpr_we_o = '1;
                csr_we_o = '1;
              end
              3'h5: begin
                csr_op_o = CSR_RWI;
                gpr_we_o = '1;
                csr_we_o = '1;
              end
              3'h6: begin
                csr_op_o = CSR_RSI;
                gpr_we_o = '1;
                csr_we_o = '1;
              end
              3'h7: begin
                csr_op_o = CSR_RCI;
                gpr_we_o = '1;
                csr_we_o = '1;
              end
              default: illegal_instr_o = '1;
            endcase
          end
        end

        default: illegal_instr_o = '1;
      endcase
    end else
      illegal_instr_o = '1;
  end

endmodule
