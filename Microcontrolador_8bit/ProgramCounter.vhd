library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

--3
---- Este contador nos sirve para saber en qué instrucción vamos de las que guardamos en la memoria.

-- Cogimos el código de ejemplo y le hicimos unos cambios para que nos sirviera con las 16 posiciones de nuestra ROM.
-- También agregamos una señal que necesitábamos para manejar el contador.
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

 -- En esta parte se hace registro que almacena la dirección actual
    signal pc_reg : unsigned(3 downto 0);

begin


-- Aqui hacemos el hroceso de actualización del contador
    process(clk, rst_n)
    begin

	 
	    -- Reiniciamos el contador cuando rst_n está en cero
        if rst_n = '0' then
            pc_reg <= (others => '0');

        elsif rising_edge(clk) then
		  
		    -- Aqui se Habilita el funcionamiento del contador

            if pc_enable = '1' then
				
				 -- Cargamos la dirección de destino para un salto

                if pc_load = '1' then
                    pc_reg <= unsigned(jump_addr);

						  
					  -- Aqui lo que hacemos es incrementar el contador en una posición
                elsif pc_inc = '1' then
                    pc_reg <= pc_reg + 1;

                end if;

            end if;

        end if;

    end process;
	 
	   -- Enviamos la dirección actual a la ROM

    pc_out <= std_logic_vector(pc_reg);

end architecture behave;