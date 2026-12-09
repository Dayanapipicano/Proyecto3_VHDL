library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity ALU is
    port (
        A       : in  data_t;
        B       : in  data_t;

        ALU_Sel : in  std_logic_vector(2 downto 0);

        Result  : out data_t;
        Zero    : out std_logic
    );
end entity ALU;

architecture behave of ALU is

    signal res : unsigned(7 downto 0);

begin

    process(A, B, ALU_Sel)

        variable a_unsigned : unsigned(7 downto 0);
        variable b_unsigned : unsigned(7 downto 0);
        variable temp       : unsigned(7 downto 0);

    begin

        a_unsigned := unsigned(A);
        b_unsigned := unsigned(B);

        temp := (others => '0');

        case ALU_Sel is

            when "000" =>
                temp := a_unsigned + b_unsigned;

            when "001" =>
                temp := a_unsigned - b_unsigned;

            when "010" =>
                temp := a_unsigned and b_unsigned;

            when "011" =>
                temp := a_unsigned or b_unsigned;

            when "100" =>
                temp := a_unsigned xor b_unsigned;

            when "101" =>
                temp := not a_unsigned;

            when "110" =>
                temp := a_unsigned + 1;

            when "111" =>
                temp := a_unsigned - 1;

            when others =>
                temp := (others => '0');

        end case;

        res <= temp;

    end process;

    Result <= std_logic_vector(res);

    Zero <= '1' when res = 0 else '0';

end architecture behave;