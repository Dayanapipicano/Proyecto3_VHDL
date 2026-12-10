library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;
-- Aquí juntamos todas las partes que fuimos haciendo para que el microcontrolador pudiera funcionar.
entity Microcontrolador_8bit is
    port (
        CLOCK_50 : in std_logic;
        rst_n    : in std_logic;

         -- Estos serian los switches para escoger el modo y controlar las luces y el ventilador
        SW_MODE  : in std_logic;
        SW_LIGHT : in std_logic;
        SW_FAN   : in std_logic;

         -- Aqui ponemos las salidas que permiten encender las luces y el ventilador
        LED_LIGHT   : out std_logic;
        FAN_CONTROL : out std_logic;

        -- Estas salidas sirven para revisar que esta pasando dentro del microcontrolador
        debug_pc      : out rom_addr_t;
        debug_ir      : out data_t;
        debug_alu_res : out data_t;
        debug_zero    : out std_logic
    );
end entity Microcontrolador_8bit;

architecture structural of Microcontrolador_8bit is

    --ADDREDPATH
	 -- Direcciones que se utilizan para buscar las instrucciones del programa
    signal program_address : rom_addr_t;
    signal jump_address    : rom_addr_t;

   -- Aqui se guardarian las instrucciones que salen de la ROM y las que se van a ejecutar
    signal rom_instruction : data_t;
    signal ir_instruction  : data_t;

	 
	 -- Se separarian las partes de la instruccion para saber que operacion y registros se van a usar
    signal opcode        : opcode_t;
    signal reg_a_select  : reg_sel_t;
    signal reg_b_select  : reg_sel_t;

    -- Estos serian los datos que salen de los registros y se utilizan para realizar las operaciones
	 --DATAPATH
    signal reg_a_data : data_t;
    signal reg_b_data : data_t;

    signal alu_result : data_t;
    signal alu_select : std_logic_vector(2 downto 0);
    signal alu_zero   : std_logic;

    signal register_write_data : data_t;

    -- Aqui ponemos las direccion que se utiliza para guardar o buscar datos en la RAM
    signal data_address : ram_addr_t;

    signal ram_read_data : data_t;
    signal ram_write_enable : std_logic;

    -- Estas serian las Señales que indican cuando se debe avanzar, guardar o realizar alguna operacion
    signal pc_enable : std_logic;
    signal pc_inc    : std_logic;
    signal pc_load   : std_logic;
    signal ir_load   : std_logic;

    signal reg_we : std_logic;

    signal select_imm : std_logic;

    signal wait_start : std_logic;
    signal wait_done  : std_logic;

    signal cpu_active : std_logic;
    signal mode_auto  : std_logic;

    -- Este seria el contador que se utiliza para medir los cinco segundos de espera
    signal wait_counter : unsigned(27 downto 0);
    signal wait_started : std_logic;

begin

   
    -- De la instrucción que leemos, sacamos qué operación vamos a realizar y cuáles registros necesitamos para ejecutarla.
  

    opcode <= ir_instruction(7 downto 4);

    reg_a_select <= ir_instruction(3 downto 2);
    reg_b_select <= ir_instruction(1 downto 0);
	 
	 -- Aqui lo que permite hacer es obtiener la direccion a la que debe ir el programa cuando se realiza un salto

    jump_address <= ir_instruction(3 downto 0);



    -- CONTADOR DE PROGRAMA: Con este contador llevariamos el control de la posición de la instrucción que se va leyendo de la memoria del programa.
 

    U_PC : entity work.ProgramCounter

        port map (
            clk       => CLOCK_50,
            rst_n     => rst_n,
            pc_enable => pc_enable,
            pc_inc    => pc_inc,
            pc_load   => pc_load,
            jump_addr => jump_address,
            pc_out    => program_address
        );


    
     -- MEMORIA DE PROGRAMA: Aqui estaria guardado el programa que debe seguir el microcontrolador, Entrega la instruccion que corresponde a la posicion actual
  

    U_ROM : entity work.MemoriaPrograma

        port map (
            address  => program_address,
            data_out => rom_instruction
        );


   -- REGISTRO DE INSTRUCCION: Este Guardaria la instruccion que se acaba de leer para poder trabajar con ella
  

    U_IR : entity work.Registro8Bit

        port map (
            clk      => CLOCK_50,
            rst_n    => rst_n,
            load_en  => ir_load,
            data_in  => rom_instruction,
            data_out => ir_instruction
        );


   
    -- UNIDAD DE CONTROL: Se encargaria de organizar el funcionamiento del microcontrolador y de indicarles a los demas modulos que deben hacer
   

    U_CONTROL : entity work.ControlUnit

        port map (
            clk        => CLOCK_50,
            rst_n      => rst_n,
            mode_auto  => mode_auto,
            opcode     => opcode,
            wait_done  => wait_done,

            pc_enable  => pc_enable,
            pc_inc     => pc_inc,
            pc_load    => pc_load,
            ir_load    => ir_load,

            reg_we     => reg_we,
            ram_we     => ram_write_enable,

            alu_sel    => alu_select,

            select_imm => select_imm,
            wait_start => wait_start,
            cpu_active => cpu_active
        );


  
     --BANCO DE REGISTROS: Esta parte Guardaria los datos que necesita el microcontrolador para realizar las operaciones y tambien permite consultar los datos cuando se necesitan
  

    U_REGISTERS : entity work.BancoRegistros

        port map (
            clk       => CLOCK_50,
            rst_n     => rst_n,

            reg_we    => reg_we,

            sel_a     => reg_a_select,
            sel_b     => reg_b_select,

            data_in   => register_write_data,

            reg_a_out => reg_a_data,
            reg_b_out => reg_b_data
        );


   
     --  ALU: Esta seria la parte encargada de realizar las operaciones matematicas y logicas, utilizando los datos que vienen del banco de registros
  

    U_ALU : entity work.ALU

        port map (
            A       => reg_a_data,
            B       => reg_b_data,
            ALU_Sel => alu_select,
            Result  => alu_result,
            Zero    => alu_zero
        );


   -- MEMORIA DE DATOS: Se utilizaria  para guardar datos y despues poder consultarlos y La direccion se toma del segundo registro
	
    data_address <= reg_b_data;

    U_RAM : entity work.MemoriaDatos

        port map (
            clk      => CLOCK_50,
            address  => data_address,
            data_in  => reg_a_data,
            ram_we   => ram_write_enable,
            data_out => ram_read_data
        );


  
    --CONTROLADOR DE ENTRADAS Y SALIDAS: En esta parte recibimos el estado de los switches y controlamos, las luces y el ventilador, según el modo de funcionamiento.
   -- También definiriamos si el microcontrolador trabaja en modo manual o automático.
   

    U_IO : entity work.IO_Controller

        port map (
            clk             => CLOCK_50,
            rst_n           => rst_n,

            mode_switch     => SW_MODE,
            light_switch    => SW_LIGHT,
            fan_switch      => SW_FAN,

            io_address      => data_address,
            io_write_data   => reg_a_data,
            io_write_enable => ram_write_enable,

            light_out       => LED_LIGHT,
            fan_out         => FAN_CONTROL,

            mode_auto       => mode_auto
        );


    
    -- SELECCION DEL DATO QUE SE VA A GUARDAR: Dependiendo de la instruccion, se escoge si se guarda un valor directo,
    -- un dato que viene de la RAM o el resultado de la ALU
    

    process(select_imm, ir_instruction, alu_result, ram_read_data)

        variable immediate_value : data_t;

    begin

        immediate_value := (others => '0');
		  
		  -- Aqui lo que se hace es que toma el valor que viene en los dos ultimos bits de la instruccion

        immediate_value(1 downto 0) :=
            ir_instruction(1 downto 0);

        if select_imm = '1' then
		  
		  -- En esta parte se escoge el valor que viene directamente en la instruccion

            register_write_data <= immediate_value;

        elsif ir_instruction(7 downto 4) = OP_LOAD then
		  
		  -- Y aqui tambien escoge el dato que se acaba de leer de la memoria RAM

            register_write_data <= ram_read_data;

        else
		  
		  -- Y en el caso de que no es ninguno de los casos anteriores, se usa el resultado de la ALU

            register_write_data <= alu_result;

        end if;

    end process;

     -- TEMPORIZADOR DE CINCO SEGUNDOS: Esta parte se encarga de contar el tiempo que debe durar la espera en el modo automatico
   

    process(CLOCK_50, rst_n)
    begin

        if rst_n = '0' then
		  
		  -- Aqui Cuando se activa el reinicio, el contador vuelve a cero

		
            wait_counter <= (others => '0');
            wait_started <= '0';
            wait_done    <= '0';

        elsif rising_edge(CLOCK_50) then

            if mode_auto = '0' then
				
				  
		  -- En este lugar si se cambia al modo manual, se reinicia el temporizador

                wait_counter <= (others => '0');
                wait_started <= '0';
                wait_done    <= '0';

            elsif wait_start = '1' then

                if wait_started = '0' then
					 
					 -- Cuando comienza la espera, el contador inicia desde cero

                    wait_counter <= (others => '0');
                    wait_started <= '1';
                    wait_done    <= '0';

                elsif wait_counter =
                    to_unsigned(WAIT_5S_CYCLES-1,
                                wait_counter'length) then
										  
					 -- Este pedaso avisa cuando ya se cumplieron los cinco segundos

                    wait_done <= '1';

                else
					 
					   -- En esta parte mientras no se cumpla el tiempo, el contador sigue aumentando

                    wait_counter <= wait_counter + 1;
                    wait_done <= '0';

                end if;

            else
                
					 
					 -- Si no se esta realizando una espera, el contador vuelve a cero
                wait_counter <= (others => '0');
                wait_started <= '0';
                wait_done    <= '0';

            end if;

        end if;

    end process;


 
  -- SALIDAS PARA REVISAR EL FUNCIONAMIENTO: Aqui lo que hicimos fue agregar estas salidas para poder revisar cómo va funcionando el microcontrolador, observando la posición del programa,
-- la instrucción que se está ejecutando y algunos resultados.
    

    debug_pc      <= program_address;
    debug_ir      <= ir_instruction;
    debug_alu_res <= alu_result;
    debug_zero    <= alu_zero;

end architecture structural;