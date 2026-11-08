-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_ex.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	EX stage of the pipeline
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
    i_rs1_data  : in std_logic_vector(XLEN-1 downto 0);
    i_rs2_data  : in std_logic_vector(XLEN-1 downto 0);
    i_branch    : in std_logic;  
    i_jump      : in std_logic;  
    i_arith     : in std_logic;                       
    i_sign      : in std_logic;
    i_imm       : in std_logic_vector(XLEN-1 downto 0);
    i_src_imm   : in std_logic;
    i_alu_op    : in std_logic_vector(ALUOP_WIDTH-1 downto 0);
    i_pc        : in std_logic_vector(XLEN-1 downto 0);
    i_rd_addr   : in std_logic_vector(REG_WIDTH-1 downto 0);
    i_rw        : in std_logic;
    i_we        : in std_logic;
    i_wb        : in std_logic;

    o_pc_transfert : out std_logic;
    o_alu_result : out std_logic_vector(XLEN-1 downto 0);
    o_store_data : out std_logic_vector(XLEN-1 downto 0);
    o_pc_target :  out  std_logic_vector(XLEN-1 downto 0);
    o_rd_addr   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_rw        : out  std_logic;
    o_we        : out  std_logic;
    o_wb        : out std_logic
    );
end entity pipeline_ex;


architecture beh of pipeline_ex is
signal alu_second_input : std_logic_vector(XLEN-1 downto 0);
signal alu_result_temp : std_logic_vector(XLEN-1 downto 0);
signal pc_target_temp : std_logic_vector(XLEN-1 downto 0);
signal pc_transfert_temp : std_logic;
signal pc_target_sum : std_logic_vector(XLEN downto 0);
begin
    alu_second_input <= i_rs2_data when i_src_imm = '0' else i_imm;

    alu:riscv_alu
    port map (
        i_arith => i_arith,
        i_sign  => i_sign,
        i_opcode => i_alu_op,
        i_shamt => alu_second_input(4 downto 0),
        i_src1 => i_rs1_data,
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
        i_sub  => '0',
        o_sum  => pc_target_sum);
    
    pc_target_temp <= pc_target_sum(XLEN-1 downto 0);
    pc_transfert_temp <= '1' when i_jump = '1' or (i_branch = '1' and alu_result_temp = x"00000000") else '0';
    
    process(i_clk, i_rstn)
    begin
        if i_rstn = '0' then
            o_store_data <= (others => '0');
            o_alu_result <= (others => '0');
            o_rd_addr <= (others => '0');
            o_rw <= '0';
            o_we <= '0';
            o_wb <= '0';
            o_pc_target <= (others => '0');
            o_pc_transfert <= '0';
        elsif rising_edge(i_clk) then
            o_store_data <= i_rs2_data;
            o_alu_result <= alu_result_temp;
            o_rd_addr <= i_rd_addr;
            o_rw <= i_rw;
            o_we <= i_we;
            o_wb <= i_wb;
            o_pc_target <= pc_target_temp;
            o_pc_transfert <= pc_transfert_temp;
        end if;
    end process;

end architecture beh;




