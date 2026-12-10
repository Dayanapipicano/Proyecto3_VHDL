library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

--9
--Memoria RAM de 256 posiciones por 8 bits.
-- Basada en el código de ejemplo compartido. Se amplió la memoria de 16 a 256 posiciones y se adaptaron los tipos de datos y señales al paquete pkg_system.
entity MemoriaDatos is
    port (
        clk      : in  std_logic;
        address  : in  ram_addr_t;
        data_in  : in  data_t;
        ram_we   : in  std_logic;
        data_out : out data_t
    );
end entity MemoriaDatos;

architecture behave of MemoriaDatos is


      -- Arreglo de 256 posiciones de 8 bits
    type ram_array_t is array (0 to RAM_DEPTH-1) of data_t;

	 
	  -- Contenido inicial de la memoria en cero
    signal ram_content : ram_array_t :=
        (others => (others => '0'));

begin


     --En este proceso hacemos que la escritura se realice siguiendo los pulsos del reloj.
    process(clk)
    begin
        if rising_edge(clk) then

		      -- Guardar el dato cuando se habilita la escritura
            if ram_we = '1' then
                ram_content(to_integer(unsigned(address))) <= data_in;
            end if;

        end if;
    end process;

     -- Entregar el dato almacenado en la dirección seleccionada
    data_out <= ram_content(to_integer(unsigned(address)));

end architecture behave;