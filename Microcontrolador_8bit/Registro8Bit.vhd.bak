library ieee;
use ieee.std_logic_1164.all;
use work.pkg_system.all;

entity Registro8Bit is
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        load_en  : in  std_logic;

        data_in  : in  data_t;
        data_out : out data_t
    );
end entity Registro8Bit;

architecture behave of Registro8Bit is

    signal instruction_reg : data_t;

begin

    process(clk, rst_n)
    begin

        if rst_n = '0' then
            instruction_reg <= (others => '0');

        elsif rising_edge(clk) then

            if load_en = '1' then
                instruction_reg <= data_in;
            end if;

        end if;

    end process;

    data_out <= instruction_reg;

end architecture behave;