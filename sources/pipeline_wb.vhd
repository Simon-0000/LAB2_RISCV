-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_wb.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	WB stage of the pipeline
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity pipeline_wb is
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
end entity pipeline_wb;


architecture beh of pipeline_wb is
begin
    
    o_rd_addr <= i_rd_addr;
    o_rd_data <= i_load_data when i_rw = '1' else i_alu_result;
    o_wb <= i_wb;

end architecture beh;




