-------------------------------------------------------------------------------
-- Project    : ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montreal
-------------------------------------------------------------------------------
-- File       : riscv_core_tb.vhd
-- Author     : Theo Dupuis
-- Created    : 2022-11-22
-------------------------------------------------------------------------------
-- Description : TestBench for riscv_core
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-- Commentaire : 
--						Le mémoire simulee MEM0 n'est adressable que par mot de 32b, 
--						le compteur de programme (adresse de l'instruction suivante) 
--						doit donc etre divise par 4 (ou srl 2) avant d'etre connecte
--						a la memoire.
--						Bien que le bus d'adressage presente une largeur de 16b,
--						seul les 9 bits de poids faible de l'adresse sont conserve 
--						en accord avec la documentation.
-------------------------------------------------------------------------------
library ieee; 
use     ieee.std_logic_1164.all;
use     ieee.numeric_std.all;

library std;
use     std.textio.all;                                                      
use     std.env.all;

library work;
use work.riscv_pkg.all;

entity riscv_core_tb is 
  generic (
    PROGRAM_NAME : string := "basic"
  );
end riscv_core_tb;

architecture tb of riscv_core_tb is

constant FILE_NAME : string := "../sources/tb_values/riscv_core_" & PROGRAM_NAME & "_tb_values.txt";
constant MEM_INIT_FILE : string := "../asm/riscv_" & PROGRAM_NAME & ".mem";
constant NBR_OF_PERIODS_TO_RUN : integer := 512;

file file_vector : text open read_mode is FILE_NAME;


  
signal	clk		: std_logic := '0';
signal	rstn		: std_logic := '0';

signal imem_en : std_logic;
signal imem_addr : std_logic_vector(DEPTH-1 downto 0);
signal imem_read : std_logic_vector(31 downto 0);
signal imem_read_delayed : std_logic_vector(31 downto 0);

signal dmem_en : std_logic;
signal dmem_we : std_logic;
signal dmem_addr : std_logic_vector(DEPTH-1 downto 0);
signal dmem_read : std_logic_vector(31 downto 0);
signal dmem_read_delayed : std_logic_vector(31 downto 0);
signal dmem_write : std_logic_vector(31 downto 0) := (others => '0');

signal mem_b_en   : std_logic;
signal mem_b_we   : std_logic;
signal mem_b_addr : std_logic_vector(DEPTH-1 downto 0);

signal tb_is_validating : std_logic := '0';
signal tb_done : std_logic := '0';

signal tb_dmem_addr : std_logic_vector(DEPTH-1 downto 0) := (others => '0');


signal imem_addr_div4 : std_logic_vector(DEPTH-1 downto 0);
signal dmem_addr_div4 : std_logic_vector(DEPTH-1 downto 0);

constant PERIOD   : time := 12 ns;

begin

mem_b_en   <= dmem_en when tb_is_validating = '0' else '1';
mem_b_we   <= dmem_we when tb_is_validating = '0' else '0';
mem_b_addr <= dmem_addr_div4 when tb_is_validating = '0' else tb_dmem_addr;

MEM0 : entity work.dpm 
  generic map (
    WIDTH => 32,
    DEPTH => 9,
    RESET => 16#00000000#,
    INIT  => MEM_INIT_FILE)
  port map (
    -- Port A
    i_a_clk   => clk,          -- Clock
    i_a_rstn  => rstn,         -- Reset Address
    i_a_en    => imem_en,            -- Port enable
    i_a_we    => '0',            -- Write enable
    i_a_addr  => imem_addr_div4(8 downto 0),     	 -- Address port			
    i_a_write => X"00000000",      	 -- Data write port
    o_a_read  => imem_read,-- Data read port
    -- Port B
    i_b_clk   => clk,          -- Clock
    i_b_rstn  => rstn,           -- Reset Address
    i_b_en    => mem_b_en,            -- Port enable
    i_b_we    => mem_b_we,                -- Write enable
    i_b_addr  => mem_b_addr,      -- Address port  --Mettre adresse initiale a 1000 kb
    i_b_write => dmem_write,     -- Data write port
    o_b_read  => dmem_read   	 -- Data read port
);

imem_read_delayed <= imem_read after 0.4 ns;
dmem_read_delayed <= dmem_read after 0.4 ns;
imem_addr_div4 <= imem_addr;
dmem_addr_div4 <= dmem_addr;

DUT : entity work.riscv_core 
port map(
	i_rstn => rstn,
	i_clk  => clk,
	o_imem_en => imem_en,
	o_imem_addr => imem_addr,
	i_imem_read => imem_read_delayed,
	o_dmem_en   => dmem_en,
	o_dmem_we   => dmem_we,
	o_dmem_addr => dmem_addr,
	i_dmem_read => dmem_read_delayed,
	o_dmem_write=> dmem_write,
-- DFT
	i_scan_en => '0',
	i_test_mode => '0',
	i_tdi => '0',
	o_tdo => open
);
	
rstn <= '1' after 2*PERIOD;
clk <= not clk after PERIOD/2 when tb_done = '0' else clk;

p_main : process
  variable expected_mem : std_logic_vector(XLEN-1 downto 0) := (others=>'0');
  variable error_count : integer := 0;
  variable line_buffer : line;
  variable mem_counter : unsigned(DEPTH-1 downto 0) := to_unsigned(2**DEPTH - 1, DEPTH);
  begin
    report "BEGIN BASIC CORE SIMULATION";
    wait for NBR_OF_PERIODS_TO_RUN*PERIOD;
    wait for PERIOD/10; -- to offset periods for writes and reads to MEM vars
    tb_is_validating <= '1';
    
while not endfile(file_vector) loop
      
      readline(file_vector, line_buffer);
      hread(line_buffer, expected_mem);
      tb_dmem_addr <= std_logic_vector(mem_counter);
      wait for PERIOD;
      
      if dmem_read /= expected_mem then
        error_count := error_count + 1;
        report "MEM[" & to_string(to_integer(mem_counter)) & "] = 0x" & to_hstring(dmem_read) & " (" & to_string(to_integer(signed(dmem_read))) & ") but should be = 0x" & to_hstring(expected_mem) & " (" & to_string(to_integer(unsigned(expected_mem))) & ")" severity WARNING;
      else
        report "MEM[" & to_string(to_integer(mem_counter)) & "] = 0x" & to_hstring(dmem_read) & " (" & to_string(to_integer(signed(dmem_read))) & ")" severity NOTE;
      end if;
      
      mem_counter := mem_counter - 1;
    end loop;

  if error_count = 0 then
    report "BASIC CORE SIMULATION ENDS, SUCCESS";
  else
    report "BASIC CORE SIMULATION ENDS, FAILED WITH " & to_string(error_count) & " ERRORS" severity ERROR;
  end if;
  tb_done <= '1';
  wait;
  end process p_main;
  
end architecture tb;
