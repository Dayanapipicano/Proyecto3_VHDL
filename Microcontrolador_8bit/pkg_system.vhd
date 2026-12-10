library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--1
-- En este paquete se guardan los valores y nombres que utilizan los demas archivos
package pkg_system is

    -- Aqui lo que hacemos es definir que los datos que vamos a manejar tienen 8 bits
    constant DATA_WIDTH : positive := 8;

    -- Aqui colocamos el tamaño de la memoria donde esta guardado el programa, tiene 16 espacios para guardar instrucciones
    constant ROM_ADDR_WIDTH : positive := 4;
    constant ROM_DEPTH      : positive := 16;

    -- En esta parte ponemos tamaño de la memoria donde se guardan los datos, tiene 256 espacios disponibles
    constant RAM_ADDR_WIDTH : positive := 8;
    constant RAM_DEPTH      : positive := 256;

    -- Aqui se indica los tamaños de los datos que se utilizan en el microcontrolador
    subtype data_t is std_logic_vector(7 downto 0);
    subtype rom_addr_t is std_logic_vector(3 downto 0);
    subtype ram_addr_t is std_logic_vector(7 downto 0);
    subtype opcode_t is std_logic_vector(3 downto 0);
    subtype reg_sel_t is std_logic_vector(1 downto 0);

  
	  -- Estos serian los codigos que nos dejan identificar cada instruccion del programa, Cada codigo indica que operacion debe realizar el microcontrolador
	  
    constant OP_NOP   : opcode_t := "0000"; -- No realiza ninguna operacion
    constant OP_LDI   : opcode_t := "0001"; -- Guarda un valor directamente en un registro
    constant OP_ADD   : opcode_t := "0010";  -- Suma dos valores
    constant OP_SUB   : opcode_t := "0011";  -- Resta dos valores
    constant OP_AND   : opcode_t := "0100";  -- Realiza una operacion AND
    constant OP_OR    : opcode_t := "0101";  -- Realiza una operacion OR
    constant OP_XOR   : opcode_t := "0110";  -- Realiza una operacion XOR
    constant OP_NOT   : opcode_t := "0111";   -- Invierte los bits de un valor
    constant OP_LOAD  : opcode_t := "1000";  -- Lee un dato guardado en la memoria
    constant OP_STORE : opcode_t := "1001";   -- Guarda un dato en la memoria
    constant OP_WAIT  : opcode_t := "1010";  -- Hace que el programa espere un tiempo
    constant OP_JUMP  : opcode_t := "1011";  -- Hace que el programa vuelva a otra instruccion

     -- Esta seria la direccion que se utiliza para controlar las salidas del microcontrolador
    constant IO_OUTPUT_ADDR : ram_addr_t := x"F0";

    
	 --Calculamos cuántos pulsos del reloj necesitamos contar para completar los cinco segundos, teniendo en cuenta que la frecuencia del reloj es de 50 MHz.
    constant WAIT_5S_CYCLES : natural := 250000000;

end package pkg_system;