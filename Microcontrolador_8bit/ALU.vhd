library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;


 -- Unidad Aritmético-Lógica de 8 bits.
--   Realiza operaciones matemáticas y lógicas entre dos datos
--  según la operación seleccionada.


--  Basada en el código de ejemplo compartido.
--  Se adaptaron los tipos de datos y la estructura interna
--  al diseño del microcontrolador.
entity ALU is
    port (
        A       : in  data_t;
        B       : in  data_t;

        ALU_Sel : in  std_logic_vector(2 downto 0);

        Result  : out data_t;
        Zero    : out std_logic
    );
end entity ALU;

architecture behave of ALU is


-- Resultado interno de 8 bits
    signal res : unsigned(7 downto 0);

begin


  -- Proceso que realiza las operaciones de la ALU
    process(A, B, ALU_Sel)
	 
	 -- Variables para trabajar con los datos como números sin signo

        variable a_unsigned : unsigned(7 downto 0);
        variable b_unsigned : unsigned(7 downto 0);
        variable temp       : unsigned(7 downto 0);

    begin

	 
	 -- Convertir las entradas a formato unsigned
        a_unsigned := unsigned(A);
        b_unsigned := unsigned(B);
		  
		    -- Inicializar el resultado

        temp := (others => '0');
		  
		     -- Seleccionar la operación que se va a realizar

        case ALU_Sel is

            when "000" =>
                temp := a_unsigned + b_unsigned; -- Suma A y B

            when "001" =>
                temp := a_unsigned - b_unsigned; -- Resta B a A

            when "010" =>
                temp := a_unsigned and b_unsigned; -- AND lógico bit a bit

            when "011" =>
                temp := a_unsigned or b_unsigned; -- OR lógico bit a bit

            when "100" =>
                temp := a_unsigned xor b_unsigned; -- XOR bit a bit

            when "101" =>
                temp := not a_unsigned; -- Invierte los bits de A

            when "110" =>
                temp := a_unsigned + 1; -- Incrementa A en uno

            when "111" =>
                temp := a_unsigned - 1; -- Decrementa A en uno

            when others =>
                temp := (others => '0'); -- Resultado en cero

        end case;
		  
		  -- Guardar el resultado de la operación

        res <= temp;

    end process;

	 
	    -- Entregar el resultado de la ALU
    Result <= std_logic_vector(res);

	 
	  -- Activar Zero cuando el resultado sea cero
    Zero <= '1' when res = 0 else '0';

end architecture behave;