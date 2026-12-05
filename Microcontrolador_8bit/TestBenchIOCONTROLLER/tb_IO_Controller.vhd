library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_IO_Controller is
end entity tb_IO_Controller;

architecture sim of tb_IO_Controller is

    constant CLK_PERIOD : time := 20 ns;

    signal clk             : std_logic := '0';
    signal rst_n           : std_logic := '0';
    signal mode_switch     : std_logic := '0';
    signal light_switch    : std_logic := '0';
    signal fan_switch      : std_logic := '0';
    signal io_address      : ram_addr_t := (others => '0');
    signal io_write_data   : data_t := (others => '0');
    signal io_write_enable : std_logic := '0';

    signal light_out : std_logic;
    signal fan_out   : std_logic;
    signal mode_auto : std_logic;

begin

    uut : entity work.IO_Controller
        port map (
            clk             => clk,
            rst_n           => rst_n,
            mode_switch     => mode_switch,
            light_switch    => light_switch,
            fan_switch      => fan_switch,
            io_address      => io_address,
            io_write_data   => io_write_data,
            io_write_enable => io_write_enable,
            light_out       => light_out,
            fan_out         => fan_out,
            mode_auto       => mode_auto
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
        -- 1. Reset activo en bajo
        rst_n           <= '0';
        mode_switch     <= '0';
        light_switch    <= '1';
        fan_switch      <= '1';
        io_address      <= (others => '0');
        io_write_data   <= x"FF";
        io_write_enable <= '0';
        wait for 25 ns;

        rst_n <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;

        -- 2. Modo manual (mode_switch = '0'): sigue a light_switch y fan_switch
        assert mode_auto = '0' and light_out = '1' and fan_out = '1'
            report "ERROR: Modo manual con switches en 1" severity error;

        light_switch <= '0';
        fan_switch   <= '0';
        wait for 10 ns;
        assert light_out = '0' and fan_out = '0'
            report "ERROR: Modo manual con switches en 0" severity error;

        -- 3. Escritura en modo manual (debe actualizar automatic_output pero NO pisar switches manuales)
        io_address      <= IO_OUTPUT_ADDR;
        io_write_data   <= x"01"; -- bit 0 = '1', bit 1 = '0'
        io_write_enable <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        io_write_enable <= '0';

        assert light_out = '0' and fan_out = '0'
            report "ERROR: En modo manual no debe tomar automatic_output" severity error;

        -- 4. Paso a modo automático (mode_switch = '1'): toma automatic_output(0) y (1)
        mode_switch  <= '1';
        light_switch <= '0';
        fan_switch   <= '1'; -- switches manuales invertidos para comprobar aislamiento
        wait for 10 ns;
        assert mode_auto = '1' and light_out = '1' and fan_out = '0'
            report "ERROR: Fallo en modo automatico con dato x01" severity error;

        -- 5. Escritura con direccion distinta a IO_OUTPUT_ADDR (no debe cambiar salida)
        io_address      <= (others => '1');
        io_write_data   <= x"02"; -- bit 0 = '0', bit 1 = '1'
        io_write_enable <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        io_write_enable <= '0';

        assert light_out = '1' and fan_out = '0'
            report "ERROR: Escritura con direccion incorrecta modifico la salida" severity error;

        -- 6. Escritura valida en IO_OUTPUT_ADDR en modo automatico (x"02" -> light=0, fan=1)
        io_address      <= IO_OUTPUT_ADDR;
        io_write_data   <= x"02";
        io_write_enable <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        io_write_enable <= '0';

        assert light_out = '0' and fan_out = '1'
            report "ERROR: Escritura valida en IO_OUTPUT_ADDR fallo en automatico" severity error;

        -- 7. Reset vuelve automatic_output a 0
        rst_n <= '0';
        wait for 15 ns;
        assert light_out = '0' and fan_out = '0'
            report "ERROR: Reset no limpio automatic_output" severity error;

        rst_n <= '1';
        wait for 15 ns;

        report "OK: tb_IO_Controller terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;