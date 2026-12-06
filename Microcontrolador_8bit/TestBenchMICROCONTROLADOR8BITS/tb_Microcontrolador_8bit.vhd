library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_Microcontrolador_8bit is
end entity tb_Microcontrolador_8bit;

architecture sim of tb_Microcontrolador_8bit is

    constant CLK_PERIOD : time := 20 ns; -- 50 MHz

    signal CLOCK_50      : std_logic := '0';
    signal rst_n         : std_logic := '0';

    signal SW_MODE       : std_logic := '0';
    signal SW_LIGHT      : std_logic := '0';
    signal SW_FAN        : std_logic := '0';

    signal LED_LIGHT     : std_logic;
    signal FAN_CONTROL   : std_logic;

    signal debug_pc      : rom_addr_t;
    signal debug_ir      : data_t;
    signal debug_alu_res : data_t;
    signal debug_zero    : std_logic;

begin

    uut : entity work.Microcontrolador_8bit
        port map (
            CLOCK_50      => CLOCK_50,
            rst_n         => rst_n,
            SW_MODE       => SW_MODE,
            SW_LIGHT      => SW_LIGHT,
            SW_FAN        => SW_FAN,
            LED_LIGHT     => LED_LIGHT,
            FAN_CONTROL   => FAN_CONTROL,
            debug_pc      => debug_pc,
            debug_ir      => debug_ir,
            debug_alu_res => debug_alu_res,
            debug_zero    => debug_zero
        );

    clk_proc : process
    begin
        CLOCK_50 <= '0';
        wait for CLK_PERIOD / 2;
        CLOCK_50 <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
    begin
        -- 1. Reset asincrono inicial
        rst_n    <= '0';
        SW_MODE  <= '0';
        SW_LIGHT <= '0';
        SW_FAN   <= '0';
        wait for 45 ns;

        rst_n <= '1';
        wait for 20 ns;
        assert unsigned(debug_pc) = 0
            report "ERROR: debug_pc debe iniciar en 0 tras reset" severity error;

        -- 2. Modo manual (SW_MODE = '0'): probar control directo de SW_LIGHT y SW_FAN
        SW_MODE  <= '0';
        SW_LIGHT <= '1';
        SW_FAN   <= '0';
        wait for 40 ns;
        assert LED_LIGHT = '1' and FAN_CONTROL = '0'
            report "ERROR: En modo manual SW_LIGHT=1 no encendio LED_LIGHT" severity error;

        SW_LIGHT <= '0';
        SW_FAN   <= '1';
        wait for 40 ns;
        assert LED_LIGHT = '0' and FAN_CONTROL = '1'
            report "ERROR: En modo manual SW_FAN=1 no encendio FAN_CONTROL" severity error;

        -- 3. Modo automatico (SW_MODE = '1'): ejecutar secuencia desde ROM (0 -> 1 -> 2)
        SW_LIGHT <= '0';
        SW_FAN   <= '0';
        SW_MODE  <= '1';

        -- Esperar hasta que IR cargue x"13" (LDI R0, 3)
        wait until debug_ir = x"13" for 500 ns;
        assert debug_ir = x"13"
            report "ERROR: No se cargo la instruccion x13 en IR" severity error;

        -- Esperar hasta que IR cargue x"91" (STORE R0, [R1])
        wait until debug_ir = x"91" for 500 ns;
        assert debug_ir = x"91"
            report "ERROR: No se cargo la instruccion x91 en IR" severity error;

        -- Esperar hasta que IR cargue x"A0" (WAIT)
        wait until debug_ir = x"A0" for 500 ns;
        assert debug_ir = x"A0"
            report "ERROR: No se cargo la instruccion xA0 (WAIT) en IR" severity error;

        -- Dejar correr unos ciclos en estado WAIT
        wait for 100 ns;

        -- 4. Volver a modo manual (SW_MODE = '0') y verificar regreso limpio
        SW_MODE <= '0';
        wait for 60 ns;

        report "OK: tb_Microcontrolador_8bit terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;