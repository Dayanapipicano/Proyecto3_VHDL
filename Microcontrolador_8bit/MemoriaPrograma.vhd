library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

--4
-- Esta memoria ROM guarda las instrucciones que va siguiendo
-- nuestro microcontrolador.

-- Tomamos el código de ejemplo y cambiamos las instrucciones para que las luces y el ventilador funcionaran automáticamente. También la dejamos con 16 espacios para guardar las instrucciones.
entity MemoriaPrograma is
    port (
        address  : in  rom_addr_t;
        data_out : out data_t
    );
end entity MemoriaPrograma;

architecture behave of MemoriaPrograma is


 -- Aqui lo que se hace es crear un espacio para guardar las 16 instrucciones del programa
    type rom_array_t is array (0 to ROM_DEPTH-1) of data_t;

	 
	 -- Aqui se guardan las instrucciones que se van a ejecutar
    constant ROM_CONTENT : rom_array_t := (

		  
		  -- Primero se encienden las luces y el ventilador
        0 => x"13", -- Guarda el valor 3 en el registro R0
        1 => x"91", -- Envia el valor guardado al puerto de salida
        2 => x"A0", -- Espera cinco segundos

         -- Despues se apagan las luces y el ventilador
        3 => x"10", -- Guarda el valor 0 en el registro R0
        4 => x"91", -- Envia el valor 0 al puerto de salida
        5 => x"A0", -- Espera cinco segundos


        -- Aqui volvemos al inicio para repetir el proceso
        6 => x"B0", -- Regresa a la primera instruccion

        -- Las posiciones que no se utilizan quedan en cero
        others => x"00"
    );

begin


     --Revisamos la dirección que llega para encontrar la instrucción correspondiente en la memoria, convirtiéndola a un número que podamos utilizar para acceder a esa posición.
    data_out <= ROM_CONTENT(to_integer(unsigned(address)));

end architecture behave;