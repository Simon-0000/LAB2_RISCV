
-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_pc_tb.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-15
-------------------------------------------------------------------------------
-- Description 	pc counter test bench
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

entity riscv_pc_tb is
end entity riscv_pc_tb;

architecture beh of riscv_pc_tb is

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

constant FILE_NAME : string := "../sources/tb_values/riscv_pc_tb_values.txt";
file file_vector : text open read_mode is FILE_NAME;

signal clk_tb       : std_logic;
signal rstn_tb      : std_logic;
signal stall_tb     : std_logic;
signal transfert_tb : std_logic;
signal target_tb    : std_logic_vector(XLEN-1 downto 0);
signal pc_tb        : std_logic_vector(XLEN-1 downto 0);

begin
    pc:riscv_pc
    generic map (
      RESET_VECTOR => 16#00000000#
    )
    port map (
      i_clk => clk_tb, 
      i_rstn => rstn_tb, 
      i_stall => stall_tb, 
      i_transfert => transfert_tb, 
      i_target => target_tb, 
      o_pc => pc_tb
    );




  p_main : process
  variable temp_rstn_tb      : std_logic;
  variable temp_stall_tb     : std_logic;
  variable temp_transfert_tb : std_logic;
  variable temp_target_tb    : std_logic_vector(XLEN-1 downto 0);
  variable pc_expected       : std_logic_vector(XLEN-1 downto 0);

  variable error_count : integer := 0;
  variable line_buffer : line;
  begin
    report "BEGIN PC SIMULATION";

    while not endfile(file_vector) loop
      readline(file_vector, line_buffer);
      read(line_buffer, temp_rstn_tb);
      read(line_buffer, temp_stall_tb);
      read(line_buffer, temp_transfert_tb);
      hread(line_buffer, temp_target_tb);
      hread(line_buffer, pc_expected);

      rstn_tb <= temp_rstn_tb;
      stall_tb <= temp_stall_tb;
      transfert_tb <= temp_transfert_tb;
      target_tb <= temp_target_tb;
      
      wait for 1 ns;
      clk_tb <= '1';
      wait for 5 ns;
      clk_tb <= '0';
      wait for 4 ns;


      if pc_expected /= pc_tb then
        error_count := error_count + 1;
        report "PC = " & to_string(pc_tb) & ", should be = " & to_string(pc_expected) severity WARNING;
      end if;
    end loop;

  if error_count = 0 then
    report "PC SIMULATION ENDS, SUCCESS";
  else
    report "PC SIMULATION ENDS, FAILED WITH " & to_string(error_count) & " ERRORS" severity ERROR;
  end if;
  wait;
  end process p_main;

end architecture beh;