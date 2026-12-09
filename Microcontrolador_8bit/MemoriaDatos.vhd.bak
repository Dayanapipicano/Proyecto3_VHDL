library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity MemoriaDatos is
    port (
        clk      : in  std_logic;
        address  : in  ram_addr_t;
        data_in  : in  data_t;
        ram_we   : in  std_logic;
        data_out : out data_t
    );
end entity MemoriaDatos;

architecture behave of MemoriaDatos is

    type ram_array_t is array (0 to RAM_DEPTH-1) of data_t;

    signal ram_content : ram_array_t :=
        (others => (others => '0'));

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if ram_we = '1' then
                ram_content(to_integer(unsigned(address))) <= data_in;
            end if;

        end if;
    end process;

    -- Lectura combinacional
    data_out <= ram_content(to_integer(unsigned(address)));

end architecture behave;