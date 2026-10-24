-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_full_adder.vhd
-- Author   Théo Dupuis  <theo.dupuis@polymtl.ca>
-- Date     2022-08-27
-------------------------------------------------------------------------------
-- Description 	adder with ripple-carry
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_full_adder is
  port (
    i_a : in std_logic;
    i_b : in std_logic;
    carry_in : in std_logic;
    carry_out : out std_logic;
    sum : out std_logic
  );
end entity riscv_full_adder;

architecture beh of riscv_full_adder is

  component riscv_half_adder is
    port (
      i_a : in  std_logic;
      i_b : in  std_logic;
      carry : out  std_logic;
      sum : out std_logic
    );
  end component riscv_half_adder;

signal carry_temp1 : std_logic := '0';
signal carry_temp2 : std_logic := '0';
signal sum_temp : std_logic := '0';

begin

  half_adder1:riscv_half_adder port map (
    i_a => i_a,
    i_b => i_b,
    carry => carry_temp1,
    sum => sum_temp
  );

  half_adder2: riscv_half_adder port map (
    i_a => carry_in,
    i_b => sum_temp,
    carry => carry_temp2,
    sum => sum
  );
  carry_out <= carry_temp1 or carry_temp2;

end architecture beh;