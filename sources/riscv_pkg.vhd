-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-------------------------------------------------------------------------------
-- File     riscv_pkg.vhd
-- Author   Mickael Fiorentino  <mickael.fiorentino@polymtl.ca>
-- Lab      GRM - Polytechnique Montreal
-- Date     2019-08-09
-------------------------------------------------------------------------------
-- Brief    Package for constants, components, and procedures
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

package riscv_pkg is

  ------------------------------------------------------------------------------
  -- MAIN PARAMETERS
  ------------------------------------------------------------------------------
  constant XLEN      : positive := 32;
  constant DEPTH     : positive := 9;
  constant BYTE      : positive := 8;
  constant ADDR_INCR : positive := integer(XLEN / BYTE);
  constant LSB       : natural  := integer(ceil(log2(real(XLEN / BYTE))));
  
  constant MEM_ADDR_WIDTH : positive := 9;
  constant RESET_VECTOR   : natural  := 16#00000000#;
  constant RESET : std_logic_vector(XLEN-1 downto 0) := std_logic_vector(to_unsigned(RESET_VECTOR, XLEN));
  
  constant REG_WIDTH : positive := 5;
  constant REG_NB    : positive := 2**REG_WIDTH;
  constant REG_X0    : std_logic_vector(REG_WIDTH-1 downto 0) := "00000";
  constant JUMP_MASK : std_logic_vector(XLEN-1 downto 0)      := X"FFFFFFFE";  



  ------------------------------------------------------------------------------
  -- PIPELINE PARAMETERS
  ------------------------------------------------------------------------------
  constant OPCODE_WIDTH     : positive := 7;
  constant FUNC3_WIDTH      : positive := 3;
  constant FUNC7_WIDTH      : positive := 7;


  ------------------------------------------------------------------------------
  -- OPCODE
  ------------------------------------------------------------------------------
  constant LUI_OPCODE : std_logic_vector := "0110111";
  constant JAL_OPCODE : std_logic_vector := "1101111";
  constant JALR_OPCODE : std_logic_vector := "1100111";
  constant BEQ_OPCODE : std_logic_vector := "1100011";
  constant LW_OPCODE : std_logic_vector := "0000011";
  constant SW_OPCODE : std_logic_vector := "0100011";
  constant ADDI_SLTI_SLTIU_XORI_ORI_ANDI_SLLI_SRLI_SRAI_OPCODE : std_logic_vector := "0010011";
  constant ADD_SUB_SLL_SLT_SLTU_XOR_SRL_SRA_OR_AND_OPCODE : std_logic_vector := "0110011";
  constant ESWP_OPCODE : std_logic_vector := "1010101";



  ------------------------------------------------------------------------------
  --  INSTRUCTION FORMATS
  ------------------------------------------------------------------------------
  constant SHAMT_H     : natural := 24;
  constant SHAMT_L     : natural := 20;
  constant SHAMT_WIDTH : natural := SHAMT_H-SHAMT_L+1;
  
  ------------------------------------------------------------------------------
  -- ALU
  ------------------------------------------------------------------------------
  constant ALUOP_WIDTH : natural := 4;
  constant ALUOP_ADD   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0000";
  constant ALUOP_SL    : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0001";
  constant ALUOP_SR    : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0010";
  constant ALUOP_SLT   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0011";
  constant ALUOP_XOR   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0100";
  constant ALUOP_OR    : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0101";
  constant ALUOP_AND   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0110";
  constant ALUOP_ESWP  : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "0111";
  constant ALUOP_OTHER : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "1000";

  ------------------------------------------------------------------------------
  -- COMPONENTS
  ------------------------------------------------------------------------------

  component riscv_half_adder is
    port (
      i_a    : in  std_logic;
      i_b    : in  std_logic;
      carry  : out  std_logic;
      sum   : out std_logic
    );
  end component riscv_half_adder;

  component riscv_full_adder is
    port (
      i_a : in std_logic;
      i_b : in std_logic;
      carry_in : in std_logic;
      carry_out : out std_logic;
      sum : out std_logic
    );
  end component riscv_full_adder;
  
  component riscv_adder is
    generic (
      N : positive);
    port (
      i_a    : in  std_logic_vector(N-1 downto 0);
      i_b    : in  std_logic_vector(N-1 downto 0);
      i_sign : in  std_logic;
      i_sub  : in  std_logic;
      o_sum  : out std_logic_vector(N downto 0));
  end component riscv_adder;

  component riscv_alu is
    port (
      i_arith  : in  std_logic;
      i_sign   : in  std_logic;
      i_opcode : in  std_logic_vector(ALUOP_WIDTH-1 downto 0);
      i_shamt  : in  std_logic_vector(SHAMT_WIDTH-1 downto 0);
      i_src1   : in  std_logic_vector(XLEN-1 downto 0);
      i_src2   : in  std_logic_vector(XLEN-1 downto 0);
      o_res    : out std_logic_vector(XLEN-1 downto 0));
  end component riscv_alu;

  component riscv_rf is
    port (
      i_clk     : in  std_logic;
      i_rstn    : in  std_logic;
      i_we      : in  std_logic;
      i_addr_ra : in  std_logic_vector(REG_WIDTH-1 downto 0);
      o_data_ra : out std_logic_vector(XLEN-1 downto 0);
      i_addr_rb : in  std_logic_vector(REG_WIDTH-1 downto 0);
      o_data_rb : out std_logic_vector(XLEN-1 downto 0);
      i_addr_w  : in  std_logic_vector(REG_WIDTH-1 downto 0);
      i_data_w  : in  std_logic_vector(XLEN-1 downto 0));
  end component riscv_rf;

  component riscv_pc is
    generic (
      RESET_VECTOR : natural);
    port (
      i_clk       : in  std_logic;
      i_rstn      : in  std_logic;
      i_stall     : in  std_logic;
      i_transfert : in  std_logic;
      i_target    : in  std_logic_vector(XLEN-1 downto 0);
      o_pc        : out std_logic_vector(XLEN-1 downto 0));
  end component riscv_pc;

  component riscv_perf is
    port (
      i_rstn   : in  std_logic;
      i_clk    : in  std_logic;
      i_en     : in  std_logic;
      o_cycles : out std_logic_vector(XLEN-1 downto 0);
      o_insts  : out std_logic_vector(XLEN-1 downto 0));
  end component riscv_perf;

  --Pipeline stages
  component pipeline_if is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;

    i_stall     : in  std_logic;
    i_transfert : in  std_logic;
    i_target    : in  std_logic_vector(XLEN-1 downto 0);
    i_flush     : in  std_logic;

    o_pc        : out std_logic_vector(XLEN-1 downto 0);
    o_imem_read : out std_logic_vector(31 downto 0);

    --memory interface
    o_a_addr  : out  std_logic_vector(DEPTH-1 downto 0);
    i_a_read  : in std_logic_vector(XLEN-1 downto 0)
    );
  end component;

  component pipeline_id is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    
    i_imem_read : in std_logic_vector(31 downto 0);
    i_flush     : in  std_logic;
    i_stall     : in  std_logic;
    i_wb        : in  std_logic;
    i_addr_w    : in  std_logic_vector(REG_WIDTH-1 downto 0);
    i_data_w    : in  std_logic_vector(XLEN-1 downto 0);
    i_pc        : in std_logic_vector(XLEN-1 downto 0);

    o_data_ra   : out std_logic_vector(XLEN-1 downto 0);
    o_data_rb   : out std_logic_vector(XLEN-1 downto 0);
    o_addr_ra   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_addr_rb   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_branch    : out  std_logic;  
    o_jump      : out  std_logic;  
    o_rw        : out  std_logic;
    o_we        : out  std_logic;
    o_wb        : out  std_logic;
    o_arith     : out  std_logic;                              
    o_sign      : out  std_logic;
    o_imm       : out  std_logic_vector(XLEN-1 downto 0);
    o_src_imm   : out  std_logic;
    o_alu_op    : out  std_logic_vector(ALUOP_WIDTH-1 downto 0);
    o_rd_addr   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_pc        : out std_logic_vector(XLEN-1 downto 0)
    );
  end component;

  component pipeline_ex is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    i_rs1_data   : in std_logic_vector(XLEN-1 downto 0);
    i_rs2_data   : in std_logic_vector(XLEN-1 downto 0);
    i_branch    : in  std_logic;  
    i_jump      : in  std_logic;  
    i_arith     : in  std_logic;                       
    i_sign      : in  std_logic;
    i_imm       : in  std_logic_vector(XLEN-1 downto 0);
    i_src_imm   : in  std_logic;
    i_alu_op    : in  std_logic_vector(ALUOP_WIDTH-1 downto 0);
    i_pc        : in  std_logic_vector(XLEN-1 downto 0);
    i_rd_addr   : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_rw        : in  std_logic;
    i_we        : in  std_logic;
    i_wb        : in std_logic;
    i_stall : in std_logic;

    o_pc_transfert : out std_logic;
    o_alu_result : out std_logic_vector(XLEN-1 downto 0);
    o_store_data : out std_logic_vector(XLEN-1 downto 0);
    o_pc_target :  out  std_logic_vector(XLEN-1 downto 0);
    o_rd_addr   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_rw        : out  std_logic;
    o_we        : out  std_logic;
    o_wb        : out std_logic
    );
  end component;


  component pipeline_me is
    port (
    i_rstn  : in std_logic;
    i_clk   : in std_logic;

    i_store_data    : in std_logic_vector(XLEN-1 downto 0);
    i_rw            : in  std_logic;
    i_we            : in  std_logic;
    i_alu_result    : in std_logic_vector(XLEN-1 downto 0);
    i_wb            : in  std_logic;
    i_rd_addr       : in std_logic_vector(REG_WIDTH-1 downto 0);

    o_load_data     : out std_logic_vector(XLEN-1 downto 0);
    o_alu_result    : out std_logic_vector(XLEN-1 downto 0);
    o_rw            : out  std_logic;
    o_wb            : out std_logic;
    o_rd_addr       : out std_logic_vector(REG_WIDTH-1 downto 0);
    
    --memory interface
    o_b_en    : out  std_logic;
    o_b_we    : out  std_logic;
    o_b_addr  : out  std_logic_vector(DEPTH-1 downto 0);
    o_b_write : out  std_logic_vector(XLEN-1 downto 0);
    i_b_read  : in std_logic_vector(XLEN-1 downto 0)
    );
  end component;

  component pipeline_wb is
    port (
    i_rd_addr       : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_rw            : in  std_logic;
    i_load_data     : in std_logic_vector(XLEN-1 downto 0);
    i_alu_result    : in std_logic_vector(XLEN-1 downto 0);
    i_wb            : in std_logic;

    o_rd_addr   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_rd_data   : out std_logic_vector(XLEN-1 downto 0);
    o_wb        : out std_logic
    );
  end component;


  component data_forwarding_handler is
    port (
    i_data_ra_id   : in std_logic_vector(XLEN-1 downto 0);
    i_data_rb_id   : in std_logic_vector(XLEN-1 downto 0);
    i_data_alu_ex   : in std_logic_vector(XLEN-1 downto 0);
    i_data_alu_me   : in std_logic_vector(XLEN-1 downto 0);
    i_data_load_data_me   : in std_logic_vector(XLEN-1 downto 0);
    
    i_addr_ra_id   : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_addr_rb_id   : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_addr_rd_ex   : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_addr_rd_me   : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_rw_ex        : in std_logic;
    i_rw_me        : in std_logic;
    i_wb_ex        : in std_logic;
    i_wb_me        : in std_logic;

    o_data_ra_ex   : out std_logic_vector(XLEN-1 downto 0);
    o_data_rb_ex   : out std_logic_vector(XLEN-1 downto 0);
    o_stall        : out std_logic

    );
  end component;

end package riscv_pkg;
