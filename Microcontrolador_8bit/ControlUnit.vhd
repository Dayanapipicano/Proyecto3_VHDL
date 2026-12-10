library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

--6
 -- Aquí controlamos las instrucciones que va ejecutando el microcontrolador y las señales que necesita cada parte para funcionar.Para eso usamos una máquina de estados.

-- Partimos del código de ejemplo y le agregamos los estados para manejar las instrucciones LDI y WAIT, además del manejo de los modos manual y automático y la conexión con el temporizador.

entity ControlUnit is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        mode_auto : in  std_logic;

        opcode    : in  opcode_t;
        wait_done : in  std_logic;

        pc_enable : out std_logic;
        pc_inc    : out std_logic;
        pc_load   : out std_logic;
        ir_load   : out std_logic;

        reg_we    : out std_logic;
        ram_we    : out std_logic;

        alu_sel   : out std_logic_vector(2 downto 0);

        select_imm : out std_logic;
        wait_start : out std_logic;
        cpu_active : out std_logic
    );
end entity ControlUnit;

architecture behave of ControlUnit is


-- Estados de operación de la unidad de control
    type state_t is (
    S_MANUAL,      -- Dejar que los interruptores controlen las salidas
    S_FETCH,       -- Buscar la instrucción que sigue en la memoria
    S_DECODE,      -- Revisar qué instrucción llegó y qué se debe hacer
    S_EXEC_ALU,    -- Realizar la operación indicada en la ALU
    S_EXEC_LDI,    -- Guardar un valor directamente en el registro
    S_EXEC_LOAD,   -- Leer un dato de la memoria y guardarlo en un registro
    S_EXEC_STORE,  -- Enviar el dato de un registro a la memoria
    S_EXEC_WAIT,   -- Esperar los cinco segundos del temporizador
    S_EXEC_JUMP,   -- Regresar o cambiar a la dirección indicada del programa
    S_EXEC_NOP     -- Pasar a la siguiente instrucción sin hacer cambios
   );

	 
	  -- Registros que almacenan el estado actual y el siguiente
    signal current_state : state_t;
    signal next_state    : state_t;

begin

     -- Actualizar el estado de la máquina en cada flanco de reloj
    process(clk, rst_n)
    begin
       
		  -- Iniciar en modo manual cuando se activa el reset
        if rst_n = '0' then
            current_state <= S_MANUAL;

        elsif rising_edge(clk) then
            current_state <= next_state;

        end if;

    end process;

    --Aquí definimos cómo pasa el microcontrolador de un estado a otro y qué señales se activan en cada caso.
    process(current_state, mode_auto, opcode, wait_done)
    begin

        -- Valores iniciales de las señales de control
        pc_enable  <= '0';
        pc_inc     <= '0';
        pc_load    <= '0';
        ir_load    <= '0';

        reg_we     <= '0';
        ram_we     <= '0';

        alu_sel    <= "000";

        select_imm <= '0';
        wait_start <= '0';
        cpu_active <= '0';

        next_state <= current_state;

        case current_state is
		  
		  -- Esperar mientras el sistema esté en modo manual

            when S_MANUAL =>

                if mode_auto = '1' then
                    next_state <= S_FETCH;
                end if;
					 
			-- Obtener la siguiente instrucción de la memoria ROM

            when S_FETCH =>

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    cpu_active <= '1';

                    pc_enable <= '1';
                    pc_inc    <= '1';
                    ir_load   <= '1';

                    next_state <= S_DECODE;

                end if;
					 
			-- Revisar qué operación nos indica el código de la instrucción.

            when S_DECODE =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
					 
					  -- Seleccionar el estado de ejecución según el opcode

                    case opcode is

                        when OP_LDI =>
                            next_state <= S_EXEC_LDI;  -- Cargar un valor inmediato en un registro

                        when OP_ADD | OP_SUB | OP_AND |
                             OP_OR | OP_XOR | OP_NOT =>
                            next_state <= S_EXEC_ALU;  -- Enviar las operaciones aritméticas y lógicas a la ALU

                        when OP_LOAD =>
                            next_state <= S_EXEC_LOAD;  -- Leer un dato de la memoria RAM

                        when OP_STORE =>
                            next_state <= S_EXEC_STORE;  -- Escribir un dato en la memoria o puerto de salida

                        when OP_WAIT =>
                            next_state <= S_EXEC_WAIT;  -- Iniciar la espera del tiempo programado

                        when OP_JUMP =>
                            next_state <= S_EXEC_JUMP;   -- Realizar un salto a otra dirección de la ROM

                        when others =>
                            next_state <= S_EXEC_NOP;  -- Ejecutar NOP si el opcode no coincide con los anteriores

                    end case;

                end if;
					 
					    -- Cargar un valor inmediato en un registro

            when S_EXEC_LDI =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    reg_we     <= '1';
                    select_imm <= '1';

                    next_state <= S_FETCH;

                end if;
					 
					 -- -- Hacer la operación matemática o lógica que corresponda en la ALU.

            when S_EXEC_ALU =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else

                    reg_we <= '1';
						  
						    -- Seleccionar la operación que realizará la ALU

                    case opcode is

                        when OP_ADD =>
                            alu_sel <= "000"; -- Seleccionar suma (A + B)

                        when OP_SUB =>
                            alu_sel <= "001";  -- Seleccionar resta (A - B)

                        when OP_AND =>
                            alu_sel <= "010";  -- Seleccionar operación AND entre A y B

                        when OP_OR =>
                            alu_sel <= "011";  -- Seleccionar operación OR entre A y B

                        when OP_XOR =>
                            alu_sel <= "100"; -- Seleccionar operación XOR entre A y B

                        when OP_NOT =>
                            alu_sel <= "101";  -- Seleccionar complemento lógico de A

                        when others =>
                            alu_sel <= "000"; -- Seleccionar suma como valor por defecto
									 
									 
			

                    end case;

                    next_state <= S_FETCH;

                end if;
					 
					  -- Leer un dato de la memoria RAM y guardarlo en un registro

            when S_EXEC_LOAD =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    reg_we <= '1';
                    next_state <= S_FETCH;

                end if;

					 
			    -- Escribir el contenido de un registro en la memoria o salida
            when S_EXEC_STORE =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    ram_we <= '1';
                    next_state <= S_FETCH;

                end if;
					 
				 -- Iniciar y esperar la finalización del temporizador

            when S_EXEC_WAIT =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else

                    wait_start <= '1';

                    if wait_done = '1' then
                        next_state <= S_FETCH;
                    end if;

                end if;
					 
					  -- activar la carga del contador de programa para realizar el salto y continuar con la instrucción de la nueva dirección.

            when S_EXEC_JUMP =>

                cpu_active <= '1';

                if mode_auto = '0' then
                    next_state <= S_MANUAL;

                else
                    pc_enable <= '1';
                    pc_load   <= '1';

                    next_state <= S_FETCH;

                end if;
					 
				 -- Continuar con la siguiente instrucción sin realizar una operación

            when S_EXEC_NOP =>

                cpu_active <= '1';
                next_state <= S_FETCH;

        end case;

    end process;

end architecture behave;