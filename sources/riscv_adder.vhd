-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_adder.vhd
-- Author   Théo Dupuis  <theo.dupuis@polymtl.ca>
-- Date     2022-08-27
-------------------------------------------------------------------------------
-- Description 	adder with ripple-carry
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity riscv_adder is
  generic (
    N : positive := 32
  );
  port (
    i_a    : in  std_logic_vector(N-1 downto 0);
    i_b    : in  std_logic_vector(N-1 downto 0);
    i_sign : in  std_logic;
    i_sub  : in  std_logic;
    o_sum  : out std_logic_vector(N downto 0)
  );
end entity riscv_adder;


architecture beh of riscv_adder is

  component riscv_full_adder is
    port (
      i_a : in std_logic;
      i_b : in std_logic;
      carry_in : in std_logic;
      carry_out : out std_logic;
      sum : out std_logic
    );
  end component riscv_full_adder;

signal i_b_extended  : std_logic_vector(N downto 0) := (others => '0');
signal i_b_temp  : std_logic_vector(N downto 0) := (others => '0');
signal i_a_temp  : std_logic_vector(N downto 0) := (others => '0');
signal carry_temp  : std_logic_vector(N+1 downto 0) := (others => '0');

begin
  carry_temp(0) <= i_sub;
  i_a_temp(N-1 downto 0) <=  i_a;
  i_a_temp(N) <= i_a(N-1) when i_sign = '1' else '0';

  i_b_extended(N-1 downto 0) <= i_b;
  i_b_extended(N) <= i_b(N-1) when i_sign = '1' else '0';
  i_b_temp <= not i_b_extended when i_sub = '1' else i_b_extended;

  GENERATE_FULL_ADDERS: for i in 0 to N  generate
    full_adder:riscv_full_adder port map (
      i_a => i_a_temp(i),
      i_b => i_b_temp(i),
      carry_in => carry_temp(i),
      carry_out => carry_temp(i+1),
      sum => o_sum(i)
    );
  end generate GENERATE_FULL_ADDERS;
end architecture beh;
