library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_ProgramCounter is
end entity tb_ProgramCounter;

architecture sim of tb_ProgramCounter is

    constant CLK_PERIOD : time := 20 ns;

    signal clk       : std_logic  := '0';
    signal rst_n     : std_logic  := '0';
    signal pc_enable : std_logic  := '0';
    signal pc_inc    : std_logic  := '0';
    signal pc_load   : std_logic  := '0';
    signal jump_addr : rom_addr_t := (others => '0');
    signal pc_out    : rom_addr_t;

begin

    uut : entity work.ProgramCounter
        port map (
            clk       => clk,
            rst_n     => rst_n,
            pc_enable => pc_enable,
            pc_inc    => pc_inc,
            pc_load   => pc_load,
            jump_addr => jump_addr,
            pc_out    => pc_out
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
        -- 1. Reset asincrono -> pc_out = x"0" (o 4 bits en cero)
        rst_n     <= '0';
        pc_enable <= '1';
        pc_inc    <= '1';
        pc_load   <= '0';
        jump_addr <= std_logic_vector(to_unsigned(5, jump_addr'length));
        wait for 25 ns;

        rst_n <= '1';
        wait for 5 ns;
        assert unsigned(pc_out) = 0
            report "ERROR: pc_out debe ser 0 tras reset" severity error;

        -- 2. Incremento secuencial (0 -> 1 -> 2) con pc_enable = '1' y pc_inc = '1'
        pc_inc <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        assert unsigned(pc_out) = 1
            report "ERROR: pc_out debe incrementar a 1" severity error;

        wait until rising_edge(clk);
        wait for 2 ns;
        assert unsigned(pc_out) = 2
            report "ERROR: pc_out debe incrementar a 2" severity error;

        -- 3. Pausa cuando pc_enable = '0' (debe retener 2 aunque pc_inc = '1')
        pc_enable <= '0';
        wait until rising_edge(clk);
        wait for 2 ns;
        assert unsigned(pc_out) = 2
            report "ERROR: Con pc_enable = '0' no debe cambiar pc_out" severity error;

        -- 4. Carga de salto (pc_enable = '1' y pc_load = '1' tiene prioridad sobre pc_inc)
        pc_enable <= '1';
        pc_load   <= '1';
        pc_inc    <= '1';
        jump_addr <= std_logic_vector(to_unsigned(6, jump_addr'length));
        wait until rising_edge(clk);
        wait for 2 ns;
        pc_load   <= '0';
        assert unsigned(pc_out) = 6
            report "ERROR: pc_load debe cargar jump_addr = 6" severity error;

        -- 5. Continuar incrementando desde 6 -> 7
        wait until rising_edge(clk);
        wait for 2 ns;
        assert unsigned(pc_out) = 7
            report "ERROR: Tras salto a 6 debe incrementar a 7" severity error;

        -- 6. Reset asincrono vuelve a 0
        rst_n <= '0';
        wait for 10 ns;
        assert unsigned(pc_out) = 0
            report "ERROR: Reset asincrono no limpio pc_out a 0" severity error;

        rst_n <= '1';
        wait for 10 ns;

        report "OK: tb_ProgramCounter terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;