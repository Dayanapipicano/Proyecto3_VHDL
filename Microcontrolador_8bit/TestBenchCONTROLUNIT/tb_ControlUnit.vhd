library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_ControlUnit is
end entity tb_ControlUnit;

architecture sim of tb_ControlUnit is

    constant CLK_PERIOD : time := 20 ns;

    signal clk        : std_logic := '0';
    signal rst_n      : std_logic := '0';
    signal mode_auto  : std_logic := '0';
    signal opcode     : opcode_t  := (others => '0');
    signal wait_done  : std_logic := '0';

    signal pc_enable  : std_logic;
    signal pc_inc     : std_logic;
    signal pc_load    : std_logic;
    signal ir_load    : std_logic;
    signal reg_we     : std_logic;
    signal ram_we     : std_logic;
    signal alu_sel    : std_logic_vector(2 downto 0);
    signal select_imm : std_logic;
    signal wait_start : std_logic;
    signal cpu_active : std_logic;

begin

    uut : entity work.ControlUnit
        port map (
            clk        => clk,
            rst_n      => rst_n,
            mode_auto  => mode_auto,
            opcode     => opcode,
            wait_done  => wait_done,
            pc_enable  => pc_enable,
            pc_inc     => pc_inc,
            pc_load    => pc_load,
            ir_load    => ir_load,
            reg_we     => reg_we,
            ram_we     => ram_we,
            alu_sel    => alu_sel,
            select_imm => select_imm,
            wait_start => wait_start,
            cpu_active => cpu_active
        );

    clk_proc : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
    begin
        -- 1. Reset asincrono -> S_MANUAL, cpu_active = '0'
        rst_n     <= '0';
        mode_auto <= '0';
        opcode    <= OP_NOP;
        wait_done <= '0';
        wait for 25 ns;

        rst_n <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        assert cpu_active = '0'
            report "ERROR: En S_MANUAL cpu_active debe ser '0'" severity error;

        -- 2. Entrar a modo automatico -> S_FETCH -> S_DECODE -> S_EXEC_LDI -> S_FETCH
        mode_auto <= '1';
        opcode    <= OP_LDI;
        wait until rising_edge(clk); -- entra a S_FETCH
        wait for 2 ns;
        assert pc_enable = '1' and pc_inc = '1' and ir_load = '1' and cpu_active = '1'
            report "ERROR: Senales en S_FETCH incorrectas" severity error;

        wait until rising_edge(clk); -- entra a S_DECODE
        wait for 2 ns;
        assert cpu_active = '1' and reg_we = '0' and ram_we = '0'
            report "ERROR: Senales en S_DECODE incorrectas" severity error;

        wait until rising_edge(clk); -- entra a S_EXEC_LDI
        wait for 2 ns;
        assert reg_we = '1' and select_imm = '1'
            report "ERROR: Senales en S_EXEC_LDI incorrectas" severity error;

        -- 3. Probar OP_ADD en S_EXEC_ALU (alu_sel = "000")
        wait until rising_edge(clk); -- S_FETCH
        opcode <= OP_ADD;
        wait until rising_edge(clk); -- S_DECODE
        wait until rising_edge(clk); -- S_EXEC_ALU
        wait for 2 ns;
        assert reg_we = '1' and alu_sel = "000"
            report "ERROR: Fallo en S_EXEC_ALU para OP_ADD" severity error;

        -- 4. Probar OP_SUB en S_EXEC_ALU (alu_sel = "001")
        wait until rising_edge(clk); -- S_FETCH
        opcode <= OP_SUB;
        wait until rising_edge(clk); -- S_DECODE
        wait until rising_edge(clk); -- S_EXEC_ALU
        wait for 2 ns;
        assert reg_we = '1' and alu_sel = "001"
            report "ERROR: Fallo en S_EXEC_ALU para OP_SUB" severity error;

        -- 5. Probar OP_LOAD (reg_we = '1') y OP_STORE (ram_we = '1')
        wait until rising_edge(clk); -- S_FETCH
        opcode <= OP_LOAD;
        wait until rising_edge(clk); -- S_DECODE
        wait until rising_edge(clk); -- S_EXEC_LOAD
        wait for 2 ns;
        assert reg_we = '1' and ram_we = '0'
            report "ERROR: Fallo en S_EXEC_LOAD" severity error;

        wait until rising_edge(clk); -- S_FETCH
        opcode <= OP_STORE;
        wait until rising_edge(clk); -- S_DECODE
        wait until rising_edge(clk); -- S_EXEC_STORE
        wait for 2 ns;
        assert ram_we = '1' and reg_we = '0'
            report "ERROR: Fallo en S_EXEC_STORE" severity error;

        -- 6. Probar OP_WAIT (espera wait_done = '1' para volver a S_FETCH)
        wait until rising_edge(clk); -- S_FETCH
        opcode    <= OP_WAIT;
        wait_done <= '0';
        wait until rising_edge(clk); -- S_DECODE
        wait until rising_edge(clk); -- S_EXEC_WAIT
        wait for 2 ns;
        assert wait_start = '1'
            report "ERROR: wait_start debe ser '1' en S_EXEC_WAIT" severity error;

        wait until rising_edge(clk); -- sigue en S_EXEC_WAIT porque wait_done = '0'
        wait for 2 ns;
        assert wait_start = '1'
            report "ERROR: Debe permanecer en S_EXEC_WAIT con wait_done = '0'" severity error;

        wait_done <= '1';
        wait until rising_edge(clk); -- avanza a S_FETCH
        wait_done <= '0';
        wait for 2 ns;
        assert pc_enable = '1' and ir_load = '1'
            report "ERROR: No salio de S_EXEC_WAIT al activar wait_done" severity error;

        -- 7. Probar OP_JUMP (pc_enable = '1', pc_load = '1')
        opcode <= OP_JUMP;
        wait until rising_edge(clk); -- S_DECODE
        wait until rising_edge(clk); -- S_EXEC_JUMP
        wait for 2 ns;
        assert pc_enable = '1' and pc_load = '1' and pc_inc = '0'
            report "ERROR: Senales en S_EXEC_JUMP incorrectas" severity error;

        -- 8. Volver a S_MANUAL si mode_auto baja a '0'
        mode_auto <= '0';
        wait until rising_edge(clk); -- S_MANUAL
        wait for 2 ns;
        assert cpu_active = '0'
            report "ERROR: Al bajar mode_auto no volvio a S_MANUAL" severity error;

        report "OK: tb_ControlUnit terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;