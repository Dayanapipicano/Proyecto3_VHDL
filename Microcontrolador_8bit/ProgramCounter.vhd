library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;


-- Contador de 4 bits para direccionar las instrucciones de la ROM.
-- Basado en el código de ejemplo compartido.
--  Se redujo el ancho de 8 a 4 bits para trabajar con las
-- 16 posiciones de nuestra memoria ROM.
-- Se agregó la señal pc_enable y se adaptaron los tipos de
-- datos al paquete pkg_system.
entity ProgramCounter is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;

        pc_enable : in  std_logic;
        pc_inc    : in  std_logic;
        pc_load   : in  std_logic;

        jump_addr : in  rom_addr_t;
        pc_out    : out rom_addr_t
    );
end entity ProgramCounter;

architecture behave of ProgramCounter is

 -- Registro que almacena la dirección actual
    signal pc_reg : unsigned(3 downto 0);

begin


-- Proceso de actualización del contador
    process(clk, rst_n)
    begin

	 
	    -- Reiniciar el contador cuando rst_n está en cero
        if rst_n = '0' then
            pc_reg <= (others => '0');

        elsif rising_edge(clk) then
		  
		    -- Habilitar el funcionamiento del contador

            if pc_enable = '1' then
				
				 -- Cargar la dirección de destino para un salto

                if pc_load = '1' then
                    pc_reg <= unsigned(jump_addr);

						  
					  -- Incrementar el contador en una posición
                elsif pc_inc = '1' then
                    pc_reg <= pc_reg + 1;

                end if;

            end if;

        end if;

    end process;
	 
	   -- Enviar la dirección actual a la ROM

    pc_out <= std_logic_vector(pc_reg);

end architecture behave;