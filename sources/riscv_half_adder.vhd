-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_half_adder.vhd
-- Author   Théo Dupuis  <theo.dupuis@polymtl.ca>
-- Date     2022-08-27
-------------------------------------------------------------------------------
-- Description 	adder with ripple-carry
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity riscv_half_adder is
  port (
    i_a    : in  std_logic;
    i_b    : in  std_logic;
    carry  : out  std_logic;
    sum   : out std_logic
  );
end entity riscv_half_adder;

architecture beh of riscv_half_adder is


begin

  sum <= i_a xor i_b;
  carry <= i_a and i_b;


end architecture beh;