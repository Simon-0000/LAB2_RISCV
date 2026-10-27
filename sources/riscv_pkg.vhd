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
  -- Instruction speed
  ------------------------------------------------------------------------------
  constant LUI_OPCODE       : std_logic_vector := "0110111";
  constant JAL_OPCODE       : std_logic_vector := "1101111";
  constant JALR_OPCODE      : std_logic_vector := "1100111";
  constant BEQ_OPCODE       : std_logic_vector := "1100011";
  constant LW_OPCODE        : std_logic_vector := "0000011";
  constant SW_OPCODE        : std_logic_vector := "0100011";
  constant ADDI_OPCODE      : std_logic_vector := "0010011";
  constant SLTI_OPCODE      : std_logic_vector := "0010011";
  constant SLTIU_OPCODE     : std_logic_vector := "0010011";
  constant XORI_OPCODE      : std_logic_vector := "0010011";
  constant ORI_OPCODE       : std_logic_vector := "0010011";
  constant ANDI_OPCODE      : std_logic_vector := "0010011";
  constant SLLI_OPCODE      : std_logic_vector := "0010011";
  constant SRLI_OPCODE      : std_logic_vector := "0010011";
  constant SRAI_OPCODE      : std_logic_vector := "0010011";
  constant ADD_OPCODE       : std_logic_vector := "0110011";
  constant SUB_OPCODE       : std_logic_vector := "0110011";
  constant SLL_OPCODE       : std_logic_vector := "0110011";
  constant SLT_OPCODE       : std_logic_vector := "0110011";  
  constant SLTU_OPCODE      : std_logic_vector := "0110011";
  constant XOR_OPCODE       : std_logic_vector := "0110011";
  constant SRL_OPCODE       : std_logic_vector := "0110011";
  constant SRA_OPCODE       : std_logic_vector := "0110011";
  constant OR_OPCODE        : std_logic_vector := "0110011";
  constant AND_OPCODE       : std_logic_vector := "0110011";




  ------------------------------------------------------------------------------
  --  INSTRUCTION FORMATS
  ------------------------------------------------------------------------------
  constant SHAMT_H     : natural := 24;
  constant SHAMT_L     : natural := 20;
  constant SHAMT_WIDTH : natural := SHAMT_H-SHAMT_L+1;
  
  ------------------------------------------------------------------------------
  -- ALU
  ------------------------------------------------------------------------------
  constant ALUOP_WIDTH : natural := 3;
  constant ALUOP_ADD   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "000";
  constant ALUOP_SL    : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "001";
  constant ALUOP_SR    : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "010";
  constant ALUOP_SLT   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "011";
  constant ALUOP_XOR   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "100";
  constant ALUOP_OR    : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "101";
  constant ALUOP_AND   : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "110";
  constant ALUOP_OTHER : std_logic_vector(ALUOP_WIDTH-1 downto 0) := "111";

  ------------------------------------------------------------------------------
  -- COMPONENTS
  ------------------------------------------------------------------------------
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

end package riscv_pkg;
