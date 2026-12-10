library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

--10

-- Aquí conectamos las entradas y salidas que usamos para manejar las luces y el ventilador, ya sea de forma manual o automática.

entity IO_Controller is
    port (
        clk : in std_logic;
        rst_n : in std_logic;

        mode_switch  : in std_logic;
        light_switch : in std_logic;
        fan_switch   : in std_logic;

        io_address      : in ram_addr_t;
        io_write_data   : in data_t;
        io_write_enable : in std_logic;

        light_out : out std_logic;
        fan_out   : out std_logic;

        mode_auto : out std_logic
    );
end entity IO_Controller;

architecture behave of IO_Controller is

-- Este seria el registro que almacena el valor de las salidas en modo automático

    signal automatic_output : data_t := (others => '0');

begin


-- Aqui lo que hacemos es indicarle el modo seleccionado
    mode_auto <= mode_switch;

    -- esta parte actualiza las salidas cuando se escribe en la dirección reservada
    process(clk, rst_n)
    begin

	 
	  -- Reiniciaamos las salidas cuando rst_n está en cero
        if rst_n = '0' then

            automatic_output <= (others => '0');

        elsif rising_edge(clk) then
		  
		   -- Guardardamos el dato si la escritura corresponde al puerto de salida

            if io_write_enable = '1' and
               io_address = IO_OUTPUT_ADDR then

                automatic_output <= io_write_data;

            end if;

        end if;

    end process;

      -- Esto selecciona el control de iluminación según el modo
    light_out <= light_switch when mode_switch = '0'
                 else automatic_output(0);

        --Y esta selecciona el control del ventilador según el modo
    fan_out <= fan_switch when mode_switch = '0'
               else automatic_output(1);

end architecture behave;