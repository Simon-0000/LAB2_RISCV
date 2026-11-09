
library ieee;
use ieee.std_logic_1164.all;

library work;
use work.riscv_pkg.all;

entity riscv_core is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    o_imem_en : out std_logic;
    o_imem_addr : out std_logic_vector(DEPTH-1 downto 0);
    i_imem_read : in std_logic_vector(31 downto 0);
    o_dmem_en : out std_logic;
    o_dmem_we : out std_logic;
    o_dmem_addr : out std_logic_vector(DEPTH-1 downto 0);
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
signal pc_temp_if_id : std_logic_vector(XLEN-1 downto 0);
signal imem_read_temp : std_logic_vector(XLEN-1 downto 0);

--ID
signal rs1_data_temp_id_fw : std_logic_vector(XLEN-1 downto 0);
signal rs2_data_temp_id_fw : std_logic_vector(XLEN-1 downto 0);
signal rs1_addr_temp : std_logic_vector(REG_WIDTH-1 downto 0);
signal rs2_addr_temp : std_logic_vector(REG_WIDTH-1 downto 0);
signal branch_temp : std_logic;  
signal jump_temp : std_logic;  
signal rw_temp_id_ex : std_logic;
signal we_temp_id_ex : std_logic;
signal wb_temp_id_ex : std_logic;
signal arith_temp : std_logic;                              
signal sign_temp : std_logic;
signal imm_temp : std_logic_vector(XLEN-1 downto 0);
signal src_imm_temp : std_logic;
signal alu_op_temp : std_logic_vector(ALUOP_WIDTH-1 downto 0);
signal rd_addr_temp_id_ex : std_logic_vector(REG_WIDTH-1 downto 0);
signal pc_temp_id_ex : std_logic_vector(XLEN-1 downto 0);

--EX
signal pc_transfert_temp_ex_if : std_logic;
signal flush_if_and_id : std_logic;
signal alu_result_temp_ex_me : std_logic_vector(XLEN-1 downto 0);
signal store_data_temp : std_logic_vector(XLEN-1 downto 0);
signal pc_target_temp : std_logic_vector(XLEN-1 downto 0);
signal rd_addr_temp_ex_me : std_logic_vector(REG_WIDTH-1 downto 0);
signal rw_temp_ex_me : std_logic;
signal we_temp_ex_me : std_logic;
signal wb_temp_ex_me : std_logic;

--ME
signal load_data_temp : std_logic_vector(XLEN-1 downto 0);
signal alu_result_temp_me_wb : std_logic_vector(XLEN-1 downto 0);
signal rw_temp_me_wb : std_logic;
signal wb_temp_me_wb : std_logic;
signal rd_addr_temp_me_wb : std_logic_vector(REG_WIDTH-1 downto 0);

--WB
signal wb_temp_wb_id : std_logic;
signal rd_data_temp_wb_id : std_logic_vector(XLEN-1 downto 0);
signal rd_addr_temp_wb_id :std_logic_vector(REG_WIDTH-1 downto 0);

-- DATA FORWARDING
signal rs1_data_temp_fw_ex : std_logic_vector(XLEN-1 downto 0);
signal rs2_data_temp_fw_ex : std_logic_vector(XLEN-1 downto 0);
signal stall : std_logic;

begin

    -- MEMORY
    o_imem_en <= not stall; 
    -- IF
    if_stage:pipeline_if 
    port map (
        i_rstn => i_rstn,
        i_clk => i_clk,

        i_stall => stall,
        i_transfert => pc_transfert_temp_ex_if,
        i_target => pc_target_temp,
        i_flush => flush_if_and_id,

        o_pc => pc_temp_if_id,
        o_imem_read => imem_read_temp,

        --memory interface
        o_a_addr => o_imem_addr,
        i_a_read => i_imem_read
    );

    -- ID
    id_stage:pipeline_id
    port map (
        i_rstn => i_rstn,
        i_clk => i_clk,
        
        i_imem_read => imem_read_temp,
        i_flush => flush_if_and_id,
        i_stall => stall,
        i_wb => wb_temp_wb_id,
        i_addr_w => rd_addr_temp_wb_id,
        i_data_w => rd_data_temp_wb_id,
        i_pc => pc_temp_if_id,

        o_data_ra => rs1_data_temp_id_fw,
        o_data_rb => rs2_data_temp_id_fw,
        o_addr_ra => rs1_addr_temp,
        o_addr_rb =>rs2_addr_temp,
        o_branch => branch_temp,
        o_jump => jump_temp,  
        o_rw => rw_temp_id_ex,
        o_we => we_temp_id_ex,
        o_wb => wb_temp_id_ex,
        o_arith =>arith_temp,                              
        o_sign => sign_temp,
        o_imm => imm_temp,
        o_src_imm => src_imm_temp,
        o_alu_op => alu_op_temp,
        o_rd_addr => rd_addr_temp_id_ex,
        o_pc => pc_temp_id_ex
    );

    -- EX
    ex_stage:pipeline_ex
    port map(
        i_rstn => i_rstn,
        i_clk => i_clk,
        i_rs1_data => rs1_data_temp_fw_ex,
        i_rs2_data => rs2_data_temp_fw_ex,
        i_branch =>branch_temp,  
        i_jump => jump_temp,  
        i_arith => arith_temp,                       
        i_sign => sign_temp,
        i_imm => imm_temp,
        i_src_imm => src_imm_temp,
        i_alu_op => alu_op_temp,
        i_pc => pc_temp_id_ex,
        i_rd_addr => rd_addr_temp_id_ex,
        i_rw => rw_temp_id_ex,
        i_we => we_temp_id_ex,
        i_wb => wb_temp_id_ex,
        i_stall => stall,

        o_pc_transfert => pc_transfert_temp_ex_if,
        o_alu_result => alu_result_temp_ex_me,
        o_store_data => store_data_temp,
        o_pc_target => pc_target_temp,
        o_rd_addr => rd_addr_temp_ex_me,
        o_rw => rw_temp_ex_me,
        o_we => we_temp_ex_me,
        o_wb => wb_temp_ex_me
    );

    flush_if_and_id <= pc_transfert_temp_ex_if and not stall; 

    -- ME
    me_stage:pipeline_me
    port map (
        i_rstn => i_rstn,
        i_clk => i_clk,

        i_store_data => store_data_temp,
        i_rw => rw_temp_ex_me,
        i_we => we_temp_ex_me,
        i_alu_result => alu_result_temp_ex_me,
        i_wb => wb_temp_ex_me,
        i_rd_addr => rd_addr_temp_ex_me,

        o_load_data => load_data_temp,
        o_alu_result => alu_result_temp_me_wb,
        o_rw => rw_temp_me_wb,
        o_wb => wb_temp_me_wb,
        o_rd_addr => rd_addr_temp_me_wb,
        
        --memory interface
        o_b_en => o_dmem_en,
        o_b_we =>  o_dmem_we,
        o_b_addr => o_dmem_addr,
        o_b_write => o_dmem_write,
        i_b_read => i_dmem_read
    );

    -- WB
    wb_stage:pipeline_wb
    port map(
        i_rd_addr => rd_addr_temp_me_wb,
        i_rw => rw_temp_me_wb,
        i_load_data => load_data_temp,
        i_alu_result => alu_result_temp_me_wb,
        i_wb => wb_temp_me_wb,

        o_rd_addr => rd_addr_temp_wb_id,
        o_rd_data => rd_data_temp_wb_id,
        o_wb => wb_temp_wb_id
    );


    -- DATA FORWARDING
    data_forwarder:data_forwarding_handler
    port map(
        i_data_ra_id => rs1_data_temp_id_fw,
        i_data_rb_id => rs2_data_temp_id_fw,
        i_data_alu_ex => alu_result_temp_ex_me,
        i_data_alu_me => alu_result_temp_me_wb,
        i_data_load_data_me => load_data_temp,
        
        i_addr_ra_id => rs1_addr_temp,
        i_addr_rb_id => rs2_addr_temp,
        i_addr_rd_ex => rd_addr_temp_ex_me,
        i_addr_rd_me => rd_addr_temp_me_wb,
        i_rw_ex => rw_temp_ex_me,
        i_rw_me => rw_temp_me_wb,
        i_wb_ex => wb_temp_ex_me,
        i_wb_me => wb_temp_me_wb,

        o_data_ra_ex => rs1_data_temp_fw_ex,
        o_data_rb_ex => rs2_data_temp_fw_ex,
        o_stall => stall

    );
end architecture beh;
