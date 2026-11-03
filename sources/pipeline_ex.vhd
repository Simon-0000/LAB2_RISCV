-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_ex.vhd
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

entity pipeline_ex is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    i_data_ra   : in std_logic_vector(XLEN-1 downto 0);
    i_data_rb   : in std_logic_vector(XLEN-1 downto 0);
    i_branch    : in  std_logic;  
    i_jump      : in  std_logic;  
    i_arith     : in  std_logic;                       
    i_sign      : in  std_logic;
    i_imm       : in  std_logic_vector(XLEN-1 downto 0);
    i_src_imm   : in  std_logic;
    i_alu_op    : in  std_logic_vector(ALUOP_WIDTH-1 downto 0);
    i_pc        : in  std_logic_vector(XLEN-1 downto 0);

    o_pc_transfert : out std_logic;
    o_alu_result : out std_logic_vector(XLEN-1 downto 0);
    o_store_data : out std_logic_vector(XLEN-1 downto 0);
    o_pc_target :  out  std_logic_vector(XLEN-1 downto 0)
    );
end entity pipeline_ex;


architecture beh of pipeline_ex is
signal alu_second_input : std_logic_vector(XLEN-1 downto 0);
signal alu_result_temp : std_logic_vector(XLEN-1 downto 0);
begin
    alu_second_input <= i_data_rb when i_src_imm = '0' else i_imm;

    alu:riscv_alu
    port map (
      i_arith => i_arith,
      i_sign  => i_sign,
      i_opcode => i_alu_op,
      i_shamt => i_imm(4 downto 0),
      i_src1 => i_data_ra,
      i_src2 => alu_second_input,
      o_res => alu_result_temp
    );

    pc_adder : riscv_adder
    generic map (
      N => XLEN)
    port map (
      i_a    => i_imm,
      i_b    => i_pc,
      i_sign => i_sign,
      i_sub  => i_arith,
      o_sum  => o_pc_target);
    
    o_pc_transfert <= '1' when i_jump = '1' or (i_branch = '1' and alu_result_temp(0) = '1') else '0';
    

    -- process(i_clk, i_rstn)
    -- begin
    --     if rising_edge(i_clk) then
    --         if i_rstn = '0' then
    --             o_alu_result <= (others => '0');
    --         else
    --             o_alu_result <= alu_result_temp;
    --         end if;
    --     end if;
    -- end process;

end architecture beh;




