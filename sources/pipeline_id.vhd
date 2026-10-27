-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_id.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	ID stage of the pipeline
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity pipeline_id is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    i_imem_read : in std_logic_vector(31 downto 0);
    i_flush     : in  std_logic;
    i_wb        : in  std_logic;
    i_addr_w    : in  std_logic_vector(REG_WIDTH-1 downto 0);
    i_data_w    : in  std_logic_vector(XLEN-1 downto 0);
    o_data_ra   : out std_logic_vector(XLEN-1 downto 0);
    o_data_rb   : out std_logic_vector(XLEN-1 downto 0);
    
    o_branch    : out  std_logic;  
    o_jump      : out  std_logic;  
    o_rw        : out  std_logic;     
    o_wb        : out  std_logic;  
    o_arith     : out  std_logic;                              
    o_sign      : out  std_logic;
    o_imm       : out  std_logic_vector(7 downto 0);
    o_src_imm   : out  std_logic_vector(7 downto 0);
    o_alu_op    : out  std_logic_vector(ALUOP_WIDTH-1 downto 0)
    );
end entity pipeline_id;


architecture beh of pipeline_id is
signal rs1_addr : std_logic_vector(REG_WIDTH-1 downto 0);
signal rs2_addr : std_logic_vector(REG_WIDTH-1 downto 0);

signal opcode : std_logic_vector(OPCODE_WIDTH-1 downto 0);

signal funct3 : std_logic_vector(FUNC3_WIDTH-1 downto 0);
signal funct7 : std_logic_vector(FUNC7_WIDTH-1 downto 0);

signal branch_temp : std_logic;  
signal jump_temp   : std_logic;  
signal rw_temp     : std_logic;     
signal wb_temp     : std_logic;  
signal arith_temp  : std_logic;                              
signal sign_temp   : std_logic;
signal imm_temp    : std_logic_vector(7 downto 0);
signal src_imm_temp: std_logic_vector(7 downto 0);
signal alu_op_temp : std_logic_vector(ALUOP_WIDTH-1 downto 0);

begin
    rf:riscv_rf
    port map (
      i_clk => i_clk ,
      i_rstn => i_rstn ,
      i_we => i_wb ,
      i_addr_ra => rs1_addr ,
      o_data_ra => o_data_ra ,
      i_addr_rb => rs2_addr ,
      o_data_rb => o_data_rb ,
      i_addr_w => i_addr_w ,
      i_data_w => i_data_w 
    );


    -- Predecode
    rs1_addr <= i_imem_read(19 downto 15);
    rs2_addr <= i_imem_read(24 downto 20);
    opcode <= i_imem_read(6 downto 0);
    funct3 <= i_imem_read(14 downto 12);
    funct7 <= i_imem_read(31 downto 25);

    -- Decode
    jump_temp <= '1' when opcode = JAL_OPCODE or opcode = JALR_OPCODE else '0';
    branch_temp <= '1' when opcode = BEQ_OPCODE else '0';
    
    rw_temp <= '1' when not (opcode = SW_OPCODE) else '0'; -- GARBAGE

    wb_temp <= '1' when not (opcode = BEQ_OPCODE or opcode = SW_OPCODE) else '0'; -- GARBAGE ?
    
    arith_temp <= funct7(5);
    
    


end architecture beh;




