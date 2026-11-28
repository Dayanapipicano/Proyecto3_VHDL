library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

entity ControlUnit is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        mode_auto : in  std_logic;

        opcode    : in  opcode_t;
        wait_done : in  std_logic;

        pc_enable : out std_logic;
        pc_inc    : out std_logic;
        pc_load   : out std_logic;
        ir_load   : out std_logic;

        reg_we    : out std_logic;
        ram_we    : out std_logic;

        alu_sel   : out std_logic_vector(2 downto 0);

        select_imm : out std_logic;
        wait_start : out std_logic;
        cpu_active : out std_logic
    );
end entity ControlUnit;

architecture behave of ControlUnit is

    type state_t is (
        S_MANUAL,
        S_FETCH,
        S_DECODE,
        S_EXEC_ALU,
        S_EXEC_LDI,
        S_EXEC_LOAD,
        S_EXEC_STORE,
        S_EXEC_WAIT,
        S_EXEC_JUMP,
        S_EXEC_NOP
    );

    signal current_state : state_t;
    signal next_state    : state_t;

begin

    -- Registro de estado
    process(clk, rst_n)
    begin

        if rst_n = '0' then
            current_state <= S_MANUAL;

        elsif rising_edge(clk) then
            current_state <= next_state;

        end if;

    end process;

    -- Lógica de transición y generación de salidas
    process(current_state, mode_auto, opcode, wait_done)
    begin

        -- Valores iniciales
        pc_enable  <= '0';
        pc_inc     <= '0';
        pc_load    <= '0';
        ir_load    <= '0';

        reg_we     <= '0';
        ram_we     <= '0';

        alu_sel    <= "000";

        select_imm <= '0';
        wait_start <= '0';
        cpu_active <= '0';

        next_state <= current_state;

        case current_state is

            when S_MANUAL =>

                if mode_auto = '1' then
                    next_state <= S_FETCH;
                end if;

            when S_FETCH =>

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    cpu_active <= '1';

                    pc_enable <= '1';
                    pc_inc    <= '1';
                    ir_load   <= '1';

                    next_state <= S_DECODE;

                end if;

            when S_DECODE =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else

                    case opcode is

                        when OP_LDI =>
                            next_state <= S_EXEC_LDI;

                        when OP_ADD | OP_SUB | OP_AND |
                             OP_OR | OP_XOR | OP_NOT =>
                            next_state <= S_EXEC_ALU;

                        when OP_LOAD =>
                            next_state <= S_EXEC_LOAD;

                        when OP_STORE =>
                            next_state <= S_EXEC_STORE;

                        when OP_WAIT =>
                            next_state <= S_EXEC_WAIT;

                        when OP_JUMP =>
                            next_state <= S_EXEC_JUMP;

                        when others =>
                            next_state <= S_EXEC_NOP;

                    end case;

                end if;

            when S_EXEC_LDI =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    reg_we     <= '1';
                    select_imm <= '1';

                    next_state <= S_FETCH;

                end if;

            when S_EXEC_ALU =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else

                    reg_we <= '1';

                    case opcode is

                        when OP_ADD =>
                            alu_sel <= "000";

                        when OP_SUB =>
                            alu_sel <= "001";

                        when OP_AND =>
                            alu_sel <= "010";

                        when OP_OR =>
                            alu_sel <= "011";

                        when OP_XOR =>
                            alu_sel <= "100";

                        when OP_NOT =>
                            alu_sel <= "101";

                        when others =>
                            alu_sel <= "000";

                    end case;

                    next_state <= S_FETCH;

                end if;

            when S_EXEC_LOAD =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    reg_we <= '1';
                    next_state <= S_FETCH;

                end if;

            when S_EXEC_STORE =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    ram_we <= '1';
                    next_state <= S_FETCH;

                end if;

            when S_EXEC_WAIT =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else

                    wait_start <= '1';

                    if wait_done = '1' then
                        next_state <= S_FETCH;
                    end if;

                end if;

            when S_EXEC_JUMP =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    pc_enable <= '1';
                    pc_load   <= '1';

                    next_state <= S_FETCH;

                end if;

            when S_EXEC_NOP =>

                cpu_active <= '1';
                next_state <= S_FETCH;

        end case;

    end process;

end architecture behave;