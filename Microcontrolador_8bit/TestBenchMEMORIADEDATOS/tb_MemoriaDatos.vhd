library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_MemoriaDatos is
end entity tb_MemoriaDatos;

architecture sim of tb_MemoriaDatos is

    constant CLK_PERIOD : time := 20 ns;

    signal clk      : std_logic  := '0';
    signal address  : ram_addr_t := (others => '0');
    signal data_in  : data_t     := (others => '0');
    signal ram_we   : std_logic  := '0';
    signal data_out : data_t;

begin

    uut : entity work.MemoriaDatos
        port map (
            clk      => clk,
            address  => address,
            data_in  => data_in,
            ram_we   => ram_we,
            data_out => data_out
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
        -- 1. Estado inicial tras inicializacion en ceros
        ram_we   <= '0';
        address  <= (others => '0');
        data_in  <= x"AA";
        wait for 10 ns;
        assert data_out = x"00"
            report "ERROR: Valor inicial en direccion 0 debe ser x00" severity error;

        -- 2. Escritura sincronica en direccion 0 con ram_we = '1'
        address  <= (others => '0');
        data_in  <= x"5A";
        ram_we   <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        ram_we   <= '0';
        assert data_out = x"5A"
            report "ERROR: Fallo al escribir x5A en direccion 0" severity error;

        -- 3. Escritura en segunda direccion (direccion 1) sin pisar direccion 0
        address  <= std_logic_vector(to_unsigned(1, address'length));
        data_in  <= x"C3";
        ram_we   <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        ram_we   <= '0';
        assert data_out = x"C3"
            report "ERROR: Fallo al escribir xC3 en direccion 1" severity error;

        -- 4. Lectura combinacional inmediata al cambiar address con ram_we = '0'
        address  <= (others => '0');
        wait for 5 ns;
        assert data_out = x"5A"
            report "ERROR: Lectura combinacional en direccion 0 fallo" severity error;

        -- 5. Intento de escritura con ram_we = '0' (no debe modificar el contenido)
        data_in  <= x"FF";
        ram_we   <= '0';
        wait until rising_edge(clk);
        wait for 2 ns;
        assert data_out = x"5A"
            report "ERROR: ram_we = '0' modifico la memoria en direccion 0" severity error;

        -- 6. Escritura en la ultima direccion valida (RAM_DEPTH - 1)
        address  <= std_logic_vector(to_unsigned(RAM_DEPTH - 1, address'length));
        data_in  <= x"7E";
        ram_we   <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        ram_we   <= '0';
        assert data_out = x"7E"
            report "ERROR: Fallo al escribir en la ultima direccion de RAM" severity error;

        report "OK: tb_MemoriaDatos terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;