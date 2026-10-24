
-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_adder_tb.vhd
-- Author   3402
-- Date     2022-08-27
-------------------------------------------------------------------------------
-- Description 	adder with ripple-carry
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

library std;
use     std.textio.all;
use     std.env.all;

entity riscv_adder_tb is
  generic (
    N : positive := 32
  );
end entity riscv_adder_tb;

architecture beh of riscv_adder_tb is
--------------------------------------
--------- COMPLETE FROM HERE ---------
  component riscv_adder is
    generic (
      N : positive);
    port (
      i_a    : in  std_logic_vector(N-1 downto 0);
      i_b    : in  std_logic_vector(N-1 downto 0);
      i_sign : in  std_logic;
      i_sub  : in  std_logic;
      o_sum  : out std_logic_vector(N downto 0));
  end component riscv_adder;

type test_vector_array is array (natural range <>) of std_logic_vector(N-1 downto 0);
constant test_vector : test_vector_array(0 to 7) := (
  std_logic_vector(to_unsigned(0, N)),
  std_logic_vector(to_unsigned(1, N)),
  (0 => '0', others => '1'),
  (others => '1'),
  (N-1 => '0', others => '1'),
  (N-1 => '1', others => '0'),
  std_logic_vector(resize(unsigned'(x"A6384FD5"), N)),
  std_logic_vector(resize(unsigned'(x"03FF9235"), N))
);

signal a_tb : std_logic_vector(N-1 downto 0) := (others=>'0');
signal b_tb : std_logic_vector(N-1 downto 0) := (others=>'0');
signal sign_tb : std_logic := '0';
signal sub_tb : std_logic := '0';
signal sum : std_logic_vector(N downto 0) := (others=>'0');

begin
    adder:riscv_adder generic map (
      N=>N
    )port map (
      i_a => a_tb,
      i_b => b_tb,
      i_sign => sign_tb,
      i_sub => sub_tb,
      o_sum => sum
    );


  p_main : process
  variable sum_expected : signed(N downto 0);
  variable error_count : integer := 0;
  begin
    report "BEGIN ADDER SIMULATION";

    for i in test_vector'range loop
      a_tb <= test_vector(i);
      for j in test_vector'range loop
        b_tb <= test_vector(j);
        for sign in 0 to 1 loop
          sign_tb <= '0' when sign = 0 else '1';
          for sub in 0 to 1 loop
            sub_tb <= '0' when sub = 0 else '1';

            if sign = 1 then
              if sub = 1 then
                sum_expected := resize(signed(test_vector(i)), N+1) - resize(signed(test_vector(j)), N+1);
              else
                sum_expected := resize(signed(test_vector(i)), N+1) + resize(signed(test_vector(j)), N+1);
              end if;
            else
              if sub = 1 then
                sum_expected := signed(resize(unsigned(test_vector(i)), N+1) - resize(unsigned(test_vector(j)), N+1));
              else
                sum_expected := signed(resize(unsigned(test_vector(i)), N+1) + resize(unsigned(test_vector(j)), N+1));
              end if;
            end if;
	          
            wait for 10 ns;
            if sum_expected /= signed(sum) then
              error_count := error_count + 1;
              report "sum = " & to_string(sum) & ", should be = " & to_string(sum_expected) severity WARNING;
            end if;
          end loop;
        end loop;
      end loop;
    end loop;

  if error_count = 0 then
    report "ADDER SIMULATION ENDS, SUCCESS";
  else
    report "ADDER SIMULATION ENDS, FAILED WITH " & to_string(error_count) & " ERRORS" severity ERROR;
  end if;
  wait;
  end process p_main;

end architecture beh;