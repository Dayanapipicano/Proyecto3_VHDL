library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pkg_system is

    -- Ancho del camino de datos
    constant DATA_WIDTH : positive := 8;

    -- Memoria de programa: 16 posiciones
    constant ROM_ADDR_WIDTH : positive := 4;
    constant ROM_DEPTH      : positive := 16;

    -- Memoria de datos: 256 posiciones
    constant RAM_ADDR_WIDTH : positive := 8;
    constant RAM_DEPTH      : positive := 256;

    -- Tipos de datos
    subtype data_t is std_logic_vector(7 downto 0);
    subtype rom_addr_t is std_logic_vector(3 downto 0);
    subtype ram_addr_t is std_logic_vector(7 downto 0);
    subtype opcode_t is std_logic_vector(3 downto 0);
    subtype reg_sel_t is std_logic_vector(1 downto 0);

    -- Códigos de operación (ISA)
    constant OP_NOP   : opcode_t := "0000";
    constant OP_LDI   : opcode_t := "0001";
    constant OP_ADD   : opcode_t := "0010";
    constant OP_SUB   : opcode_t := "0011";
    constant OP_AND   : opcode_t := "0100";
    constant OP_OR    : opcode_t := "0101";
    constant OP_XOR   : opcode_t := "0110";
    constant OP_NOT   : opcode_t := "0111";
    constant OP_LOAD  : opcode_t := "1000";
    constant OP_STORE : opcode_t := "1001";
    constant OP_WAIT  : opcode_t := "1010";
    constant OP_JUMP  : opcode_t := "1011";

    -- Dirección reservada para el puerto de salida
    constant IO_OUTPUT_ADDR : ram_addr_t := x"F0";

    -- 5 segundos con reloj de 50 MHz
    constant WAIT_5S_CYCLES : natural := 250000000;

end package pkg_system;