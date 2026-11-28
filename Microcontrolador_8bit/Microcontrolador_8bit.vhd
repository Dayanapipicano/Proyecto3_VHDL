library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity Microcontrolador_8bit is
    port (
        CLOCK_50 : in std_logic;
        rst_n    : in std_logic;

        -- Entradas de los switches
        SW_MODE  : in std_logic;
        SW_LIGHT : in std_logic;
        SW_FAN   : in std_logic;

        -- Salidas físicas
        LED_LIGHT   : out std_logic;
        FAN_CONTROL : out std_logic;

        -- Salidas de depuración
        debug_pc      : out rom_addr_t;
        debug_ir      : out data_t;
        debug_alu_res : out data_t;
        debug_zero    : out std_logic
    );
end entity Microcontrolador_8bit;

architecture structural of Microcontrolador_8bit is

    -- ADDRESS PATH DE PROGRAMA
    signal program_address : rom_addr_t;
    signal jump_address    : rom_addr_t;

    -- INSTRUCCIÓN
    signal rom_instruction : data_t;
    signal ir_instruction  : data_t;

    signal opcode        : opcode_t;
    signal reg_a_select  : reg_sel_t;
    signal reg_b_select  : reg_sel_t;

    -- DATAPATH
    signal reg_a_data : data_t;
    signal reg_b_data : data_t;

    signal alu_result : data_t;
    signal alu_select : std_logic_vector(2 downto 0);
    signal alu_zero   : std_logic;

    signal register_write_data : data_t;

    -- ADDRESS PATH DE DATOS
    signal data_address : ram_addr_t;

    signal ram_read_data : data_t;
    signal ram_write_enable : std_logic;

    -- SEÑALES DE CONTROL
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

    -- TEMPORIZADOR
    signal wait_counter : unsigned(27 downto 0);
    signal wait_started : std_logic;

begin

   
    -- DECODIFICACIÓN DE LA INSTRUCCIÓN
  

    opcode <= ir_instruction(7 downto 4);

    reg_a_select <= ir_instruction(3 downto 2);
    reg_b_select <= ir_instruction(1 downto 0);

    jump_address <= ir_instruction(3 downto 0);



    -- 1. PROGRAM COUNTER
 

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


    
    -- 2. MEMORIA DE PROGRAMA ROM
  

    U_ROM : entity work.MemoriaPrograma

        port map (
            address  => program_address,
            data_out => rom_instruction
        );


   
    -- 3. INSTRUCTION REGISTER
  

    U_IR : entity work.Registro8Bit

        port map (
            clk      => CLOCK_50,
            rst_n    => rst_n,
            load_en  => ir_load,
            data_in  => rom_instruction,
            data_out => ir_instruction
        );


   
    -- 4. UNIDAD DE CONTROL
   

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


  
    -- 5. BANCO DE REGISTROS
  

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


   
    -- 6. ALU
  

    U_ALU : entity work.ALU

        port map (
            A       => reg_a_data,
            B       => reg_b_data,
            ALU_Sel => alu_select,
            Result  => alu_result,
            Zero    => alu_zero
        );


    -- 7. ADDRESS PATH DE DATOS Y MEMORIA RAM
   

    -- Bus de direcciones de datos independiente
    data_address <= reg_b_data;

    U_RAM : entity work.MemoriaDatos

        port map (
            clk      => CLOCK_50,
            address  => data_address,
            data_in  => reg_a_data,
            ram_we   => ram_write_enable,
            data_out => ram_read_data
        );


  
    -- 8. CONTROLADOR DE ENTRADAS Y SALIDAS
   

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


    
    -- 9. MULTIPLEXOR DE DATOS PARA EL BANCO DE REGISTROS
    

    process(select_imm, ir_instruction, alu_result, ram_read_data)

        variable immediate_value : data_t;

    begin

        immediate_value := (others => '0');

        immediate_value(1 downto 0) :=
            ir_instruction(1 downto 0);

        if select_imm = '1' then

            register_write_data <= immediate_value;

        elsif ir_instruction(7 downto 4) = OP_LOAD then

            register_write_data <= ram_read_data;

        else

            register_write_data <= alu_result;

        end if;

    end process;

    -- 10. TEMPORIZADOR DE CINCO SEGUNDOS
   

    process(CLOCK_50, rst_n)
    begin

        if rst_n = '0' then

            wait_counter <= (others => '0');
            wait_started <= '0';
            wait_done    <= '0';

        elsif rising_edge(CLOCK_50) then

            if mode_auto = '0' then

                wait_counter <= (others => '0');
                wait_started <= '0';
                wait_done    <= '0';

            elsif wait_start = '1' then

                if wait_started = '0' then

                    wait_counter <= (others => '0');
                    wait_started <= '1';
                    wait_done    <= '0';

                elsif wait_counter =
                    to_unsigned(WAIT_5S_CYCLES-1,
                                wait_counter'length) then

                    wait_done <= '1';

                else

                    wait_counter <= wait_counter + 1;
                    wait_done <= '0';

                end if;

            else

                wait_counter <= (others => '0');
                wait_started <= '0';
                wait_done    <= '0';

            end if;

        end if;

    end process;


 
    -- SALIDAS DE DEPURACIÓN
    

    debug_pc      <= program_address;
    debug_ir      <= ir_instruction;
    debug_alu_res <= alu_result;
    debug_zero    <= alu_zero;

end architecture structural;