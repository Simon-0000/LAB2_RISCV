
-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     riscv_alu_tb.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-15
-------------------------------------------------------------------------------
-- Description 	ALU test bench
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

entity riscv_alu_tb is
  generic (
    N : positive := 32
  );
end entity riscv_alu_tb;

architecture beh of riscv_alu_tb is

component riscv_alu is
  port (
    i_arith  : in  std_logic;
    i_sign   : in  std_logic;
    i_opcode : in  std_logic_vector(ALUOP_WIDTH-1 downto 0);
    i_shamt  : in  std_logic_vector(SHAMT_WIDTH-1 downto 0);
    i_src1   : in  std_logic_vector(XLEN-1 downto 0);
    i_src2   : in  std_logic_vector(XLEN-1 downto 0);
    o_res    : out std_logic_vector(XLEN-1 downto 0));
end component riscv_alu;

constant FILE_NAME : string := "../sources/tb_values/riscv_alu_tb_values.txt";
file file_vector : text open read_mode is FILE_NAME;

signal arith_tb  : std_logic;
signal sign_tb   : std_logic;
signal opcode_tb : std_logic_vector(ALUOP_WIDTH-1 downto 0);
signal shamt_tb  : std_logic_vector(SHAMT_WIDTH-1 downto 0);
signal src1_tb   : std_logic_vector(XLEN-1 downto 0);
signal src2_tb   : std_logic_vector(XLEN-1 downto 0);
signal res_tb    : std_logic_vector(XLEN-1 downto 0);

begin
    alu:riscv_alu port map (
      i_arith => arith_tb,
      i_sign => sign_tb,
      i_opcode => opcode_tb,
      i_shamt => shamt_tb,
      i_src1 => src1_tb,
      i_src2 => src2_tb,
      o_res => res_tb
    );


  p_main : process
  variable temp_arith_tb  : std_logic;
  variable temp_sign_tb   : std_logic;
  variable temp_opcode_tb : std_logic_vector(ALUOP_WIDTH-1 downto 0);
  variable temp_shamt_tb  : std_logic_vector(SHAMT_WIDTH-1 downto 0);
  variable temp_src1_tb   : std_logic_vector(XLEN-1 downto 0);
  variable temp_src2_tb   : std_logic_vector(XLEN-1 downto 0);
  variable res_expected   : std_logic_vector(XLEN-1 downto 0);

  variable error_count : integer := 0;
  variable line_buffer : line;
  begin
    report "BEGIN ALU SIMULATION";

    while not endfile(file_vector) loop
      readline(file_vector, line_buffer);
      read(line_buffer, temp_arith_tb);
      read(line_buffer, temp_sign_tb);
      read(line_buffer, temp_opcode_tb);
      read(line_buffer, temp_shamt_tb);
      hread(line_buffer, temp_src1_tb);
      hread(line_buffer, temp_src2_tb);
      hread(line_buffer, res_expected);

      arith_tb <= temp_arith_tb;
      sign_tb <= temp_sign_tb;
      opcode_tb <= temp_opcode_tb;
      shamt_tb <= temp_shamt_tb;
      src1_tb <= temp_src1_tb;
      src2_tb <= temp_src2_tb;

      wait for 10 ns;
      if res_tb /= res_expected then
        error_count := error_count + 1;
        report "result = " & to_string(res_tb) & ", should be = " & to_string(res_expected) severity WARNING;
      end if;
    end loop;

  if error_count = 0 then
    report "ALU SIMULATION ENDS, SUCCESS";
  else
    report "ALU SIMULATION ENDS, FAILED WITH " & to_string(error_count) & " ERRORS" severity ERROR;
  end if;
  wait;
  end process p_main;

end architecture beh;