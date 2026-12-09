library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


-- En este paquete se guardan los valores y nombres que utilizan los demas archivos
package pkg_system is

    -- Define que los datos que vamos a manejar tienen 8 bits
    constant DATA_WIDTH : positive := 8;

    -- Define el tamaño de la memoria donde esta guardado el programa
    -- Tiene 16 espacios para guardar instrucciones
    constant ROM_ADDR_WIDTH : positive := 4;
    constant ROM_DEPTH      : positive := 16;

    -- Define el tamaño de la memoria donde se guardan los datos
    -- Tiene 256 espacios disponibles
    constant RAM_ADDR_WIDTH : positive := 8;
    constant RAM_DEPTH      : positive := 256;

    -- Aqui se definen los tamaños de los datos que se utilizan en el microcontrolador
    subtype data_t is std_logic_vector(7 downto 0);
    subtype rom_addr_t is std_logic_vector(3 downto 0);
    subtype ram_addr_t is std_logic_vector(7 downto 0);
    subtype opcode_t is std_logic_vector(3 downto 0);
    subtype reg_sel_t is std_logic_vector(1 downto 0);

    -- Códigos de operación (ISA)
	  -- Estos son los codigos que identifican cada instruccion del programa
    -- Cada codigo indica que operacion debe realizar el microcontrolador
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

     -- Esta es la direccion que se utiliza para controlar las salidas del microcontrolador
    constant IO_OUTPUT_ADDR : ram_addr_t := x"F0";

    
	 -- Cantidad de pulsos que se deben contar para completar cinco segundos
    -- Se calcula teniendo en cuenta que el reloj trabaja a 50 MHz
    constant WAIT_5S_CYCLES : natural := 250000000;

end package pkg_system;