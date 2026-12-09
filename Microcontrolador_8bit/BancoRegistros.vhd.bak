library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity BancoRegistros is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;

        reg_we    : in  std_logic;

        sel_a     : in  reg_sel_t;
        sel_b     : in  reg_sel_t;

        data_in   : in  data_t;

        reg_a_out : out data_t;
        reg_b_out : out data_t
    );
end entity BancoRegistros;

architecture behave of BancoRegistros is

    type reg_array_t is array (0 to 3) of data_t;

    signal regs : reg_array_t;

begin

    process(clk, rst_n)
    begin

        if rst_n = '0' then

            regs(0) <= x"00";
            regs(1) <= x"F0";
            regs(2) <= x"00";
            regs(3) <= x"00";

        elsif rising_edge(clk) then

            if reg_we = '1' then
                regs(to_integer(unsigned(sel_a))) <= data_in;
            end if;

        end if;

    end process;

    -- Lectura combinacional de los registros
    reg_a_out <= regs(to_integer(unsigned(sel_a)));
    reg_b_out <= regs(to_integer(unsigned(sel_b)));

end architecture behave;