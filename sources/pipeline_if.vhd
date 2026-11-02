-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_if.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	IF stage of the pipeline
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity pipeline_if is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    o_imem_en : out std_logic;
    o_imem_addr : out std_logic_vector(8 downto 0);
    o_imem_read : out std_logic_vector(31 downto 0);
    i_imem_read : in std_logic_vector(31 downto 0);
    i_stall     : in  std_logic;
    i_transfert : in  std_logic;
    i_target    : in  std_logic_vector(XLEN-1 downto 0);
    i_flush     : in  std_logic;
    o_pc        : out std_logic_vector(XLEN-1 downto 0)
    );
end entity pipeline_if;


architecture beh of pipeline_if is
signal pc_temp : std_logic_vector(XLEN-1 downto 0);

begin

    pc:riscv_pc
    generic map (
      RESET_VECTOR => 16#00000000#
    )
    port map (
      i_clk => i_clk, 
      i_rstn => i_rstn, 
      i_stall => i_stall, 
      i_transfert => i_transfert, 
      i_target => i_target, 
      o_pc => pc_temp
    );
    o_imem_addr <= pc_temp(10 downto 2); 
    o_imem_en <= '1'; 
    
    process(i_clk, i_rstn)
    begin
        if i_rstn = '0' then
            o_imem_read <= (others => '0');
            o_pc <= (others => '0');
        elsif rising_edge(i_clk) then
            if i_flush = '1' then
                o_imem_read <= (others => '0');
                o_pc <= (others => '0');
            elsif i_stall = '0' then
                o_imem_read <= i_imem_read;
                o_pc <= pc_temp;
            end if;
        end if;
    end process;
end architecture beh;




