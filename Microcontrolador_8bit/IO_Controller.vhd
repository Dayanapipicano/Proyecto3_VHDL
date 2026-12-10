library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

--10

-- En este módulo conectamos las entradas y salidas del microcontrolador, también manejamos la selección entre el modo manual y automático y el control de las luces y el ventilador.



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

-- Registro que almacena el valor de las salidas en modo automático

    signal automatic_output : data_t := (others => '0');

begin


-- Indicar el modo seleccionado
    mode_auto <= mode_switch;

    -- Actualizar las salidas cuando se escribe en la dirección reservada
    process(clk, rst_n)
    begin

	 
	  -- Reiniciar las salidas cuando rst_n está en cero
        if rst_n = '0' then

            automatic_output <= (others => '0');

        elsif rising_edge(clk) then
		  
		   -- Guardar el dato si la escritura corresponde al puerto de salida

            if io_write_enable = '1' and
               io_address = IO_OUTPUT_ADDR then

                automatic_output <= io_write_data;

            end if;

        end if;

    end process;

      -- Seleccionar el control de iluminación según el modo
    light_out <= light_switch when mode_switch = '0'
                 else automatic_output(0);

        -- Seleccionar el control del ventilador según el modo
    fan_out <= fan_switch when mode_switch = '0'
               else automatic_output(1);

end architecture behave;