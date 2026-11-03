-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_me.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	ME stage of the pipeline
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity pipeline_me is
    generic (
        DEPTH : integer := 10
    );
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
end entity pipeline_me;


architecture beh of pipeline_me is
begin
    o_b_write <= i_store_data;
    o_b_en <= '1' when i_we = '1' or  i_rw = '1' else '0';
    o_b_we <= i_we;
    o_b_addr <= i_alu_result(DEPTH + 1 downto 2);

    process(i_clk, i_rstn)
    begin
        if i_rstn = '0' then
            o_load_data <= (others => '0');
            o_alu_result <= (others => '0');
            o_wb <= '0';
            o_rw <= '0';
            o_rd_addr <= (others => '0');
        elsif rising_edge(i_clk) then
            o_load_data <= i_b_read;
            o_alu_result <= i_alu_result;
            o_wb <= i_wb;
            o_rw <= i_rw;
            o_rd_addr <= i_rd_addr;
        end if;
    end process;
end architecture beh;




