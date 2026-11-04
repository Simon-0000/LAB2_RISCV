-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     data_forwarding_handler.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	Forwarding handler to solve data hazards
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity data_forwarding_handler is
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
end entity data_forwarding_handler;


architecture beh of data_forwarding_handler is

begin
    process (all)
    begin
        o_stall <= '0';
        o_data_ra_ex <= i_data_ra_id;
        o_data_rb_ex <= i_data_rb_id;

        --ra handling
        if not(i_addr_ra_id = REG_X0) then
            if (i_addr_ra_id = i_addr_rd_ex) and (i_wb_ex = '1') then --Handle EX output forwarding OR stalling to prepare for the ME forwarding
                if i_rw_ex = '1' then
                    o_stall <= '1';
                else
                    o_data_ra_ex <= i_data_alu_ex;
                end if;
            elsif (i_addr_ra_id = i_addr_rd_me) and (i_wb_me = '1') then --Handle ME output forwarding
                if i_rw_me = '1' then
                    o_data_ra_ex <= i_data_load_data_me;
                else
                    o_data_ra_ex <= i_data_alu_me;
                end if;
            end if;
        end if;

        --rb handling
        if not(i_addr_rb_id = REG_X0) then
            if (i_addr_rb_id = i_addr_rd_ex) and (i_wb_ex = '1') then --Handle EX output forwarding OR stalling to prepare for the ME forwarding
                if i_rw_ex = '1' then
                    o_stall <= '1';
                else
                    o_data_rb_ex <= i_data_alu_ex;
                end if;
            elsif (i_addr_rb_id = i_addr_rd_me) and (i_wb_me = '1') then --Handle ME output forwarding
                if i_rw_me = '1' then
                    o_data_rb_ex <= i_data_load_data_me;
                else
                    o_data_rb_ex <= i_data_alu_me;
                end if;
            end if;
        end if;
    end process;
end architecture beh;




