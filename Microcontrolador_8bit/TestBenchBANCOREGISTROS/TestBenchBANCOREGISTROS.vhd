library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_BancoRegistros is
end entity tb_BancoRegistros;

architecture sim of tb_BancoRegistros is

    constant CLK_PERIOD : time := 20 ns; -- 50 MHz

    signal clk       : std_logic := '0';
    signal rst_n     : std_logic := '0';
    signal reg_we    : std_logic := '0';
    signal sel_a     : reg_sel_t := "00";
    signal sel_b     : reg_sel_t := "01";
    signal data_in   : data_t    := (others => '0');
    signal reg_a_out : data_t;
    signal reg_b_out : data_t;

begin

    clk_proc : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    uut : entity work.BancoRegistros
        port map (
            clk       => clk,
            rst_n     => rst_n,
            reg_we    => reg_we,
            sel_a     => sel_a,
            sel_b     => sel_b,
            data_in   => data_in,
            reg_a_out => reg_a_out,
            reg_b_out => reg_b_out
        );

    stim_proc : process
    begin
        -- 1. Reset activo: R0=00, R1=F0, R2=00, R3=00
        rst_n  <= '0';
        reg_we <= '0';
        sel_a  <= "00";
        sel_b  <= "01";
        wait for 2 * CLK_PERIOD;

        assert reg_a_out = x"00" and reg_b_out = x"F0"
            report "ERROR: Valores iniciales incorrectos en R0 o R1 tras reset"
            severity error;

        sel_a <= "10";
        sel_b <= "11";
        wait for 5 ns;
        assert reg_a_out = x"00" and reg_b_out = x"00"
            report "ERROR: Valores iniciales incorrectos en R2 o R3 tras reset"
            severity error;

        -- 2. Liberar reset y escribir x"03" en R0 (sel_a = "00")
        rst_n <= '1';
        wait until rising_edge(clk);
        sel_a   <= "00";
        sel_b   <= "01"; -- Verifica R1 en x"F0"
        data_in <= x"03";
        reg_we  <= '1';
        wait until rising_edge(clk);
        reg_we  <= '0';
        wait for 5 ns;

        assert reg_a_out = x"03" and reg_b_out = x"F0"
            report "ERROR: No se guardo x03 en R0 o cambio R1"
            severity error;

        -- 3. Probar que con reg_we = '0' no se sobrescribe R0
        data_in <= x"AA";
        wait until rising_edge(clk);
        wait for 5 ns;
        assert reg_a_out = x"03"
            report "ERROR: R0 cambio con reg_we = '0'"
            severity error;

        -- 4. Escribir en R2 (sel_a = "10") y R3 (sel_a = "11")
        wait until rising_edge(clk);
        sel_a   <= "10";
        data_in <= x"12";
        reg_we  <= '1';
        wait until rising_edge(clk);
        sel_a   <= "11";
        data_in <= x"34";
        wait until rising_edge(clk);
        reg_we  <= '0';
        wait for 5 ns;

        sel_a <= "10";
        sel_b <= "11";
        wait for 5 ns;
        assert reg_a_out = x"12" and reg_b_out = x"34"
            report "ERROR: Fallo al escribir o leer R2/R3"
            severity error;

        report "OK: tb_BancoRegistros terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;