library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_MemoriaPrograma is
end entity tb_MemoriaPrograma;

architecture sim of tb_MemoriaPrograma is

    signal address  : rom_addr_t := (others => '0');
    signal data_out : data_t;

begin

    uut : entity work.MemoriaPrograma
        port map (
            address  => address,
            data_out => data_out
        );

    stim_proc : process
    begin
        -- 0 => x"13" (LDI R0, 3)
        address <= std_logic_vector(to_unsigned(0, address'length));
        wait for 10 ns;
        assert data_out = x"13"
            report "ERROR: Fallo en direccion 0 (esperado x13)" severity error;

        -- 1 => x"91" (STORE R0, [R1])
        address <= std_logic_vector(to_unsigned(1, address'length));
        wait for 10 ns;
        assert data_out = x"91"
            report "ERROR: Fallo en direccion 1 (esperado x91)" severity error;

        -- 2 => x"A0" (WAIT)
        address <= std_logic_vector(to_unsigned(2, address'length));
        wait for 10 ns;
        assert data_out = x"A0"
            report "ERROR: Fallo en direccion 2 (esperado xA0)" severity error;

        -- 3 => x"10" (LDI R0, 0)
        address <= std_logic_vector(to_unsigned(3, address'length));
        wait for 10 ns;
        assert data_out = x"10"
            report "ERROR: Fallo en direccion 3 (esperado x10)" severity error;

        -- 4 => x"91" (STORE R0, [R1])
        address <= std_logic_vector(to_unsigned(4, address'length));
        wait for 10 ns;
        assert data_out = x"91"
            report "ERROR: Fallo en direccion 4 (esperado x91)" severity error;

        -- 5 => x"A0" (WAIT)
        address <= std_logic_vector(to_unsigned(5, address'length));
        wait for 10 ns;
        assert data_out = x"A0"
            report "ERROR: Fallo en direccion 5 (esperado xA0)" severity error;

        -- 6 => x"B0" (JUMP 0)
        address <= std_logic_vector(to_unsigned(6, address'length));
        wait for 10 ns;
        assert data_out = x"B0"
            report "ERROR: Fallo en direccion 6 (esperado xB0)" severity error;

        -- Direccion no programada (ej. 7) -> debe entregar x"00" por others => x"00"
        address <= std_logic_vector(to_unsigned(7, address'length));
        wait for 10 ns;
        assert data_out = x"00"
            report "ERROR: Fallo en direccion 7 (esperado x00 por others)" severity error;

        -- Ultima direccion valida (ROM_DEPTH - 1) -> x"00"
        address <= std_logic_vector(to_unsigned(ROM_DEPTH - 1, address'length));
        wait for 10 ns;
        assert data_out = x"00"
            report "ERROR: Fallo en ultima direccion de ROM (esperado x00)" severity error;

        report "OK: tb_MemoriaPrograma terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;