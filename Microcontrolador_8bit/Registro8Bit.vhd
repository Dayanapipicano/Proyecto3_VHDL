library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

--Registro de 8 bits con carga habilitada y reset asíncrono.
-- Almacena temporalmente un dato durante la ejecución
-- del microcontrolador.

-- Basado en el código de ejemplo compartido por el profesor.
-- Se adaptaron los tipos de datos al paquete pkg_system y se
-- cambió el nombre de la señal interna para identificar
-- el registro de instrucciones.
entity Registro8Bit is
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        load_en  : in  std_logic;

        data_in  : in  data_t;
        data_out : out data_t
    );
end entity Registro8Bit;

architecture behave of Registro8Bit is


  -- Registro interno de 8 bits
    signal instruction_reg : data_t;

begin


-- Proceso de almacenamiento del dato
    process(clk, rst_n)
    begin

	 
	 
	 -- Limpiar el registro cuando se activa el reset
        if rst_n = '0' then
            instruction_reg <= (others => '0');

        elsif rising_edge(clk) then

		  
		    -- Cargar el dato cuando se habilita el registro
            if load_en = '1' then
                instruction_reg <= data_in;
            end if;

        end if;

    end process;
	 
	   -- Entregar el dato almacenado

    data_out <= instruction_reg;

end architecture behave;