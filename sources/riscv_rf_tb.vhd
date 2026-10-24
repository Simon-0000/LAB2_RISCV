
-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_rf_tb.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-15
-------------------------------------------------------------------------------
-- Description 	register file test bench
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use ieee.std_logic_textio.all;

library std;
use std.textio.all;
use std.env.all;

library work;
use work.riscv_pkg.all;

entity riscv_rf_tb is
end entity riscv_rf_tb;

architecture beh of riscv_rf_tb is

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


constant FILE_NAME : string := "../sources/tb_values/riscv_rf_tb_values.txt";
file file_vector : text open read_mode is FILE_NAME;

signal clk_tb     : std_logic;
signal rstn_tb    : std_logic;
signal we_tb      : std_logic;
signal addr_ra_tb : std_logic_vector(REG_WIDTH-1 downto 0);
signal data_ra_tb : std_logic_vector(XLEN-1 downto 0);
signal addr_rb_tb : std_logic_vector(REG_WIDTH-1 downto 0);
signal data_rb_tb : std_logic_vector(XLEN-1 downto 0);
signal addr_w_tb  : std_logic_vector(REG_WIDTH-1 downto 0);
signal data_w_tb  : std_logic_vector(XLEN-1 downto 0);

begin
    rf:riscv_rf
    port map (
      i_clk => clk_tb ,
      i_rstn => rstn_tb ,
      i_we => we_tb ,
      i_addr_ra => addr_ra_tb ,
      o_data_ra => data_ra_tb ,
      i_addr_rb => addr_rb_tb ,
      o_data_rb => data_rb_tb ,
      i_addr_w => addr_w_tb ,
      i_data_w => data_w_tb 
    );

  p_main : process
  variable temp_rstn_tb     : std_logic;
  variable temp_we_tb       : std_logic;
  variable temp_addr_ra_tb  : std_logic_vector(REG_WIDTH-1 downto 0);
  variable data_ra_expected : std_logic_vector(XLEN-1 downto 0);
  variable temp_addr_rb_tb  : std_logic_vector(REG_WIDTH-1 downto 0);
  variable data_rb_expected : std_logic_vector(XLEN-1 downto 0);
  variable temp_addr_w_tb   : std_logic_vector(REG_WIDTH-1 downto 0);
  variable temp_data_w_tb   : std_logic_vector(XLEN-1 downto 0);

  variable error_count : integer := 0;
  variable line_buffer : line;
  begin
    report "BEGIN RF SIMULATION";

    while not endfile(file_vector) loop
      readline(file_vector, line_buffer);
      read(line_buffer, temp_rstn_tb);
      read(line_buffer, temp_we_tb);
      read(line_buffer, temp_addr_ra_tb);
      hread(line_buffer, data_ra_expected);
      read(line_buffer, temp_addr_rb_tb);
      hread(line_buffer, data_rb_expected);
      read(line_buffer, temp_addr_w_tb);
      hread(line_buffer, temp_data_w_tb);

      rstn_tb <= temp_rstn_tb;
      we_tb <= temp_we_tb;
      addr_ra_tb <= temp_addr_ra_tb;
      addr_rb_tb <= temp_addr_rb_tb;
      addr_w_tb <= temp_addr_w_tb;
      data_w_tb <= temp_data_w_tb;
      
      wait for 1 ns;
      clk_tb <= '1';
      wait for 5 ns;
      clk_tb <= '0';
      wait for 4 ns;

      if data_ra_tb /= data_ra_expected then
        error_count := error_count + 1;
        report "Register a = " & to_string(data_ra_tb) & ", should be = " & to_string(data_ra_expected) severity WARNING;
      end if;
      if data_rb_tb /= data_rb_expected then
        error_count := error_count + 1;
        report "Register b = " & to_string(data_rb_tb) & ", should be = " & to_string(data_rb_expected) severity WARNING;
      end if;
    end loop;

  if error_count = 0 then
    report "RF SIMULATION ENDS, SUCCESS";
  else
    report "RF SIMULATION ENDS, FAILED WITH " & to_string(error_count) & " ERRORS" severity ERROR;
  end if;
  wait;
  end process p_main;

end architecture beh;