library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity MemoriaPrograma is
    port (
        address  : in  rom_addr_t;
        data_out : out data_t
    );
end entity MemoriaPrograma;

architecture behave of MemoriaPrograma is

    type rom_array_t is array (0 to ROM_DEPTH-1) of data_t;

    constant ROM_CONTENT : rom_array_t := (

        0 => x"13", -- LDI R0, 3: encender luces y ventilador
        1 => x"91", -- STORE R0, [R1]: escribir en puerto de salida
        2 => x"A0", -- WAIT: esperar 5 segundos

        3 => x"10", -- LDI R0, 0: apagar ambos actuadores
        4 => x"91", -- STORE R0, [R1]
        5 => x"A0", -- WAIT: esperar 5 segundos

        6 => x"B0", -- JUMP 0: repetir programa

        others => x"00"
    );

begin

    data_out <= ROM_CONTENT(to_integer(unsigned(address)));

end architecture behave;