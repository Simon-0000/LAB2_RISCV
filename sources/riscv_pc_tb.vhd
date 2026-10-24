
-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_adder_tb.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-15
-------------------------------------------------------------------------------
-- Description 	adder with ripple-carry
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use ieee.std_logic_textio.all;

library std;
use std.textio.all;
use std.env.all;

entity riscv_adder_tb is
  generic (
    N : positive := 32
  );
end entity riscv_adder_tb;

architecture beh of riscv_adder_tb is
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

constant FILE_NAME : string := "../sources/tb_values/riscv_adder_tb_values.txt";
file file_vector : text open read_mode is FILE_NAME;

signal a_tb : std_logic_vector(N-1 downto 0) := (others=>'0');
signal b_tb : std_logic_vector(N-1 downto 0) := (others=>'0');
signal sign_tb : std_logic := '0';
signal sub_tb : std_logic := '0';
signal sum_tb : std_logic_vector(N downto 0) := (others=>'0');

begin
    adder:riscv_adder generic map (
      N=>N
    )port map (
      i_a => a_tb,
      i_b => b_tb,
      i_sign => sign_tb,
      i_sub => sub_tb,
      o_sum => sum_tb
    );


  p_main : process
  variable temp_a_tb : std_logic_vector(N-1 downto 0) := (others=>'0');
  variable temp_b_tb : std_logic_vector(N-1 downto 0) := (others=>'0');
  variable temp_sign_tb : std_logic := '0';
  variable temp_sub_tb : std_logic := '0';
  variable sum_expected : std_logic_vector(N downto 0) := (others=>'0');

  variable error_count : integer := 0;
  variable line_buffer : line;
  begin
    report "BEGIN ADDER SIMULATION";

    while not endfile(file_vector) loop
      readline(file_vector, line_buffer);
      hread(line_buffer, temp_a_tb);
      hread(line_buffer, temp_b_tb);
      read(line_buffer, temp_sign_tb);
      read(line_buffer, temp_sub_tb);
      hread(line_buffer, sum_expected);
      a_tb <= temp_a_tb;
      b_tb <= temp_b_tb;
      sign_tb <= temp_sign_tb;
      sub_tb <= temp_sub_tb;

      wait for 10 ns;
      if signed(sum_expected) /= signed(sum_tb) then
        error_count := error_count + 1;
        report "sum = " & to_string(sum_tb) & ", should be = " & to_string(sum_expected) severity WARNING;
      end if;
    end loop;

  if error_count = 0 then
    report "ADDER SIMULATION ENDS, SUCCESS";
  else
    report "ADDER SIMULATION ENDS, FAILED WITH " & to_string(error_count) & " ERRORS" severity ERROR;
  end if;
  wait;
  end process p_main;

end architecture beh;