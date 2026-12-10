library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

--5
---- Usamos este registro para guardar temporalmente los datos mientras se van ejecutando las instrucciones.

-- Partimos del código de ejemplo y lo ajustamos a nuestro proyecto,cambiando los tipos de datos y el nombre de la señal interna para identificar mejor el registro de instrucciones.
entity Registro8Bit is
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic; --BUTTON[0]
        load_en  : in  std_logic;

        data_in  : in  data_t;
        data_out : out data_t
    );
end entity Registro8Bit;

architecture behave of Registro8Bit is


  -- esto seira un registro interno de 8 bits
    signal instruction_reg : data_t;

begin


-- Aqui se hace el proceso de almacenamiento del dato
    process(clk, rst_n)
    begin

	 
	 
	 -- Limpia el registro cuando se activa el reset
        if rst_n = '0' then
            instruction_reg <= (others => '0');

        elsif rising_edge(clk) then

		  
		    -- Cargargamos el dato cuando se habilita el registro
            if load_en = '1' then
                instruction_reg <= data_in;
            end if;

        end if;

    end process;
	 
	   -- Se entrega el dato almacenado

    data_out <= instruction_reg;

end architecture behave;