-------------------------------------------------------------------------------
-- Project  ELE8304 : Circuits intégrés à très grande échelle
-- Polytechnique Montréal
-------------------------------------------------------------------------------
-- File     pipeline_id.vhd
-- Author   Simon Asmar, Sebastian Cristescu
-- Date     2026-10-27
-------------------------------------------------------------------------------
-- Description 	ID stage of the pipeline
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.riscv_pkg.all;

entity pipeline_id is
    port (
    i_rstn : in std_logic;
    i_clk : in std_logic;
    
    i_imem_read : in std_logic_vector(31 downto 0);
    i_flush     : in  std_logic;
    i_stall     : in  std_logic;
    i_wb        : in  std_logic;
    i_addr_w    : in  std_logic_vector(REG_WIDTH-1 downto 0);
    i_data_w    : in  std_logic_vector(XLEN-1 downto 0);
    i_pc        : in std_logic_vector(XLEN-1 downto 0);

    o_data_ra   : out std_logic_vector(XLEN-1 downto 0);
    o_data_rb   : out std_logic_vector(XLEN-1 downto 0);
    o_addr_ra   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_addr_rb   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_branch    : out  std_logic;  
    o_jump      : out  std_logic;  
    o_rw        : out  std_logic;
    o_we        : out  std_logic;
    o_wb        : out  std_logic;
    o_arith     : out  std_logic;                              
    o_sign      : out  std_logic;
    o_imm       : out  std_logic_vector(XLEN-1 downto 0);
    o_src_imm   : out  std_logic;
    o_alu_op    : out  std_logic_vector(ALUOP_WIDTH-1 downto 0);
    o_rd_addr   : out std_logic_vector(REG_WIDTH-1 downto 0);
    o_pc        : out std_logic_vector(XLEN-1 downto 0)
    );
end entity pipeline_id;


architecture beh of pipeline_id is
signal rs1_addr : std_logic_vector(REG_WIDTH-1 downto 0);
signal rs2_addr : std_logic_vector(REG_WIDTH-1 downto 0);

signal opcode : std_logic_vector(OPCODE_WIDTH-1 downto 0);

signal funct3 : std_logic_vector(FUNC3_WIDTH-1 downto 0);
signal funct7 : std_logic_vector(FUNC7_WIDTH-1 downto 0);

signal branch_temp : std_logic;  
signal jump_temp   : std_logic;  
signal rw_temp     : std_logic;     
signal we_temp     : std_logic;     
signal wb_temp     : std_logic;  
signal arith_temp  : std_logic;                              
signal sign_temp   : std_logic;
signal imm_temp    : std_logic_vector(XLEN-1 downto 0);
signal src_imm_temp: std_logic;
signal alu_op_temp : std_logic_vector(ALUOP_WIDTH-1 downto 0);
signal rd_addr_temp : std_logic_vector(REG_WIDTH-1 downto 0);
signal rf_addr_ra : std_logic_vector(REG_WIDTH-1 downto 0);
signal rf_addr_rb : std_logic_vector(REG_WIDTH-1 downto 0);

signal eswp_big_endian_temp : std_logic;  
signal eswp_uses_imm_temp : std_logic;  

begin
    rf:riscv_rf
    port map (
        i_clk => i_clk ,
        i_rstn => i_rstn ,
        i_we => i_wb ,
        i_addr_ra => rf_addr_ra ,
        o_data_ra => o_data_ra ,
        i_addr_rb => rf_addr_rb ,
        o_data_rb => o_data_rb ,
        i_addr_w => i_addr_w ,
        i_data_w => i_data_w 
    );


    -- Predecode
    rs1_addr <= i_imem_read(19 downto 15);
    rs2_addr <= i_imem_read(24 downto 20);
    opcode <= i_imem_read(6 downto 0);
    funct3 <= i_imem_read(14 downto 12);
    funct7 <= i_imem_read(31 downto 25);

    eswp_big_endian_temp <= funct3(0);
    eswp_uses_imm_temp <= funct3(funct3'length-1);

    rf_addr_ra <= o_addr_ra when i_stall = '1' else rs1_addr;
    rf_addr_rb <= o_addr_rb when i_stall = '1' else rs2_addr;
    -- Decode
    rd_addr_temp <= i_imem_read(11 downto 7);
    jump_temp <= '1' when opcode = JAL_OPCODE or opcode = JALR_OPCODE else '0';
    branch_temp <= '1' when opcode = BEQ_OPCODE else '0';
    
    rw_temp <= '1'  when opcode = LW_OPCODE else '0';
    
    we_temp <= '1' when opcode = SW_OPCODE else '0';
    
    wb_temp <= '1' when not (opcode = BEQ_OPCODE or opcode = SW_OPCODE) else '0';
    
    arith_temp <= '1' when (opcode = BEQ_OPCODE) or 
                           (opcode = ADD_SUB_SLL_SLT_SLTU_XOR_SRL_SRA_OR_AND_OPCODE and funct7(5) = '1') or
                           (opcode = ADDI_SLTI_SLTIU_XORI_ORI_ANDI_SLLI_SRLI_SRAI_OPCODE and funct3 = "101" and funct7(5) = '1') or
                           (opcode = ESWP_OPCODE and eswp_big_endian_temp = '1') -- when arith is 1: big to little, when arith is 0: little to big
                  else '0';
    sign_temp <= '0' when (funct3 = "011" and (opcode = ADDI_SLTI_SLTIU_XORI_ORI_ANDI_SLLI_SRLI_SRAI_OPCODE or opcode = ADD_SUB_SLL_SLT_SLTU_XOR_SRL_SRA_OR_AND_OPCODE)) or
                            (opcode = ESWP_OPCODE and eswp_uses_imm_temp = '0') 
                        else '1';
    
    with opcode select
    imm_temp <= i_imem_read(31 downto 12) & x"000" when LUI_OPCODE,
                (31 downto 21 => i_imem_read(31)) & i_imem_read(31) & i_imem_read(19 downto 12) & i_imem_read(20) & i_imem_read(30 downto 21) & '0' when JAL_OPCODE,
                (31 downto 13 => i_imem_read(31)) & i_imem_read(31) & i_imem_read(7) & i_imem_read(30 downto 25) & i_imem_read(11 downto 8) & '0' when BEQ_OPCODE,
                (31 downto 12 => i_imem_read(31)) & i_imem_read(31 downto 25) & i_imem_read(11 downto 7) when SW_OPCODE,
                (31 downto 12 => i_imem_read(31)) & i_imem_read(31 downto 20) when JALR_OPCODE | LW_OPCODE | ADDI_SLTI_SLTIU_XORI_ORI_ANDI_SLLI_SRLI_SRAI_OPCODE | ESWP_OPCODE,
                (others => '0') when others;
    src_imm_temp <= '1' when opcode = ADDI_SLTI_SLTIU_XORI_ORI_ANDI_SLLI_SRLI_SRAI_OPCODE or opcode = JALR_OPCODE or opcode = LUI_OPCODE or opcode = SW_OPCODE or opcode = LW_OPCODE or opcode = ESWP_OPCODE else '0';
    
    process(all)
    begin
        case opcode is
            when LW_OPCODE | SW_OPCODE =>
                alu_op_temp <= ALUOP_ADD;
            when LUI_OPCODE =>
                alu_op_temp <= ALUOP_OTHER;
            when ESWP_OPCODE =>
                alu_op_temp <= ALUOP_ESWP;
            when others =>
                case funct3 is
                    when "000"  => alu_op_temp <= ALUOP_ADD;
                    when "001"  => alu_op_temp <= ALUOP_SL;
                    when "010"  => alu_op_temp <= ALUOP_SLT;
                    when "011"  => alu_op_temp <= ALUOP_SLT;
                    when "100"  => alu_op_temp <= ALUOP_XOR;
                    when "101"  => alu_op_temp <= ALUOP_SR;
                    when "110"  => alu_op_temp <= ALUOP_OR;
                    when "111"  => alu_op_temp <= ALUOP_AND;
                    when others => alu_op_temp <= ALUOP_ADD;
                end case;
        end case;
    end process;


    process(i_clk, i_rstn)
    begin
        if i_rstn = '0' then
            o_branch <= '0';
            o_jump <= '0';
            o_rw <= '0';
            o_we <= '0';
            o_wb <= '0';
            o_arith <= '0';
            o_sign <= '0';
            o_imm <= (others => '0');
            o_src_imm <= '0';
            o_alu_op <= (others => '0');
            o_rd_addr <= (others => '0');
            o_pc <= (others => '0');
            o_addr_ra <= (others => '0');
            o_addr_rb <= (others => '0');
        elsif rising_edge(i_clk) then
            if i_flush = '1' then
                o_branch <= '0';
                o_jump <= '0';
                o_rw <= '0';
                o_we <= '0';
                o_wb <= '0';
                o_arith <= '0';
                o_sign <= '0';
                o_imm <= (others => '0');
                o_src_imm <= '0';
                o_alu_op <= (others => '0');
                o_rd_addr <= (others => '0');
                o_pc <= (others => '0');
                o_addr_ra <= (others => '0');
                o_addr_rb <= (others => '0');
            elsif i_stall = '0' then
                o_branch <= branch_temp;
                o_jump <= jump_temp;
                o_rw <= rw_temp;
                o_we <= we_temp;
                o_wb <= wb_temp;
                o_arith <= arith_temp;
                o_sign <= sign_temp;
                o_imm <= imm_temp;
                o_src_imm <= src_imm_temp;
                o_alu_op <= alu_op_temp;
                o_rd_addr <= rd_addr_temp;
                o_pc <= i_pc;
                o_addr_ra <= rs1_addr;
                o_addr_rb <= rs2_addr;
            end if;
        end if;
    end process;

end architecture beh;




