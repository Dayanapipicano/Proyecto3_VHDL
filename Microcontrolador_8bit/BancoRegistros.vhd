library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;


--7
 --Creamos un banco de cuatro registros de 8 bits para guardar datos. Desde aquí podemos leer dos registros al mismo tiempo cuando los necesitamos.

-- Basado en el código de ejemplo compartido, se adaptaron los tipos de datos al paquete pkg_system y se modificaron los valores iniciales de los registros.
entity BancoRegistros is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;

        reg_we    : in  std_logic;

        sel_a     : in  reg_sel_t;
        sel_b     : in  reg_sel_t;

        data_in   : in  data_t;

        reg_a_out : out data_t;
        reg_b_out : out data_t
    );
end entity BancoRegistros;

architecture behave of BancoRegistros is

  -- Arreglo de 4 registros de 8 bits

    type reg_array_t is array (0 to 3) of data_t;
	 
	 -- Registros internos

    signal regs : reg_array_t;

begin


 -- Proceso de escritura y reinicio de los registros
    process(clk, rst_n)
    begin

	 
	 
        -- Valores iniciales de los registros
        if rst_n = '0' then
		  
		      --bit 0 luz
				--bit 1 ventilador

            regs(0) <= x"00"; -- R0 inicia en cero
            regs(1) <= x"F0"; -- R1 almacena la dirección del puerto de salida
            regs(2) <= x"00"; -- R2 inicia en cero
            regs(3) <= x"00"; -- R3 inicia en cero

        elsif rising_edge(clk) then

		  
		   -- Guardar el dato en el registro seleccionado
            if reg_we = '1' then
                regs(to_integer(unsigned(sel_a))) <= data_in;
            end if;

        end if;

    end process;

   
	   -- Lectura de los registros seleccionados
    reg_a_out <= regs(to_integer(unsigned(sel_a)));
    reg_b_out <= regs(to_integer(unsigned(sel_b)));

end architecture behave;