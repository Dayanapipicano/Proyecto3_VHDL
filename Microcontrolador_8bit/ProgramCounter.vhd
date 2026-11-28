library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity ProgramCounter is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;

        pc_enable : in  std_logic;
        pc_inc    : in  std_logic;
        pc_load   : in  std_logic;

        jump_addr : in  rom_addr_t;
        pc_out    : out rom_addr_t
    );
end entity ProgramCounter;

architecture behave of ProgramCounter is

    signal pc_reg : unsigned(3 downto 0);

begin

    process(clk, rst_n)
    begin

        if rst_n = '0' then
            pc_reg <= (others => '0');

        elsif rising_edge(clk) then

            if pc_enable = '1' then

                if pc_load = '1' then
                    pc_reg <= unsigned(jump_addr);

                elsif pc_inc = '1' then
                    pc_reg <= pc_reg + 1;

                end if;

            end if;

        end if;

    end process;

    pc_out <= std_logic_vector(pc_reg);

end architecture behave;