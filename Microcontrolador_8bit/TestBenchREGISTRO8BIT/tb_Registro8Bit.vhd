library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

entity tb_Registro8Bit is
end entity tb_Registro8Bit;

architecture sim of tb_Registro8Bit is

    constant CLK_PERIOD : time := 20 ns;

    signal clk      : std_logic := '0';
    signal rst_n    : std_logic := '0';
    signal load_en  : std_logic := '0';
    signal data_in  : data_t    := (others => '0');
    signal data_out : data_t;

begin

    uut : entity work.Registro8Bit
        port map (
            clk      => clk,
            rst_n    => rst_n,
            load_en  => load_en,
            data_in  => data_in,
            data_out => data_out
        );

    clk_proc : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
    begin
        -- 1. Reset asincrono en bajo -> limpia instruction_reg y data_out a x"00"
        rst_n   <= '0';
        load_en <= '1';
        data_in <= x"FF";
        wait for 25 ns;

        rst_n <= '1';
        wait for 5 ns;
        assert data_out = x"00"
            report "ERROR: data_out debe ser x00 tras reset" severity error;

        -- 2. Carga sincrona con load_en = '1' en flanco de subida de clk
        load_en <= '0';
        data_in <= x"A5";
        wait until rising_edge(clk);
        wait for 2 ns;
        assert data_out = x"00"
            report "ERROR: Con load_en = '0' no debe cargar dato" severity error;

        load_en <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        load_en <= '0';
        assert data_out = x"A5"
            report "ERROR: Fallo al cargar xA5 con load_en = '1'" severity error;

        -- 3. Retencion del valor aunque cambie data_in y load_en = '0'
        data_in <= x"3C";
        wait until rising_edge(clk);
        wait for 2 ns;
        assert data_out = x"A5"
            report "ERROR: No retuvo xA5 cuando load_en = '0'" severity error;

        -- 4. Carga de un segundo valor y reset asincrono inmediato
        data_in <= x"7E";
        load_en <= '1';
        wait until rising_edge(clk);
        wait for 2 ns;
        load_en <= '0';
        assert data_out = x"7E"
            report "ERROR: Fallo al cargar x7E" severity error;

        rst_n <= '0';
        wait for 10 ns;
        assert data_out = x"00"
            report "ERROR: Reset asincrono no limpio data_out a x00" severity error;

        rst_n <= '1';
        wait for 10 ns;

        report "OK: tb_Registro8Bit terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;