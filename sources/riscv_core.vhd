
library ieee;
use ieee.std_logic_1164.all;

library work;
use work.riscv_pkg.all;

entity riscv_core is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    o_imem_en : out std_logic;
    o_imem_addr : out std_logic_vector(8 downto 0);
    i_imem_read : in std_logic_vector(31 downto 0);
    o_dmem_en : out std_logic;
    o_dmem_we : out std_logic;
    o_dmem_addr : out std_logic_vector(8 downto 0);
    i_dmem_read : in std_logic_vector(31 downto 0);
    o_dmem_write : out std_logic_vector(31 downto 0);
    -- DFT
    i_scan_en : in std_logic;
    i_test_mode : in std_logic;
    i_tdi : in std_logic;
    o_tdo : out std_logic);
end entity riscv_core;

architecture beh of riscv_core is


-- IF
signal transfert_temp : std_logic := '0';
signal target_temp : std_logic_vector(XLEN-1 downto 0) := (others => '0');
signal pc_temp : std_logic_vector(XLEN-1 downto 0) := (others => '0');
signal imem_read_temp : std_logic_vector(XLEN-1 downto 0) := (others => '0');

--ID
signal rs1_data_temp : std_logic_vector(XLEN-1 downto 0);
signal rs2_data_temp : std_logic_vector(XLEN-1 downto 0);
signal branch_temp : std_logic;  
signal jump_temp : std_logic;  
signal rw_temp : std_logic;
signal we_temp : std_logic;
signal wb_temp_id_ex : std_logic;
signal arith_temp : std_logic;                              
signal sign_temp : std_logic;
signal imm_temp : std_logic_vector(XLEN-1 downto 0);
signal src_imm_temp : std_logic;
signal alu_op_temp : std_logic_vector(ALUOP_WIDTH-1 downto 0);
signal rd_addr_temp_id_ex : std_logic_vector(REG_WIDTH-1 downto 0);

--WB
signal wb_temp_wb_id : std_logic := '0';
signal rd_data_temp : std_logic_vector(XLEN-1 downto 0);
signal rd_addr_temp_wb_id :std_logic_vector(REG_WIDTH-1 downto 0);

begin

    -- MEMORY
    o_imem_en <= '1';--TODO Change that

    -- IF
    if_stage:pipeline_if 
    generic map (
        DEPTH=>DEPTH
    )
    port map (
        i_rstn => i_rstn,
        i_clk => i_clk,

        i_stall => '0', --TODO Change that
        i_transfert => transfert_temp,
        i_target => target_temp,
        i_flush => '0', --TODO Change that

        o_pc => pc_temp,
        o_imem_read => imem_read_temp,

        --memory interface
        o_a_addr => o_imem_addr,
        i_a_read => i_imem_read
    );

  id_stage:pipeline_id
    port map (
    i_rstn => i_rstn,
    i_clk => i_clk,
    
    i_imem_read => imem_read_temp,
    i_flush => '0',
    i_wb => wb_temp_wb_id,
    i_addr_w => rd_addr_temp_wb_id,
    i_data_w => rd_data_temp,

    o_data_ra => rs1_data_temp,
    o_data_rb => rs2_data_temp,
    o_branch => branch_temp,
    o_jump => jump_temp,  
    o_rw => rw_temp,
    o_we => we_temp,
    o_wb => wb_temp_id_ex,
    o_arith =>arith_temp,                              
    o_sign => sign_temp,
    o_imm => imm_temp,
    o_src_imm => src_imm_temp,
    o_alu_op => alu_op_temp,
    o_rd_addr => rd_addr_temp_id_ex
    );


end architecture beh;
