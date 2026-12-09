library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_system.all;

entity tb_ALU is
end entity tb_ALU;

architecture sim of tb_ALU is

    signal A       : data_t := (others => '0');
    signal B       : data_t := (others => '0');
    signal ALU_Sel : std_logic_vector(2 downto 0) := (others => '0');
    signal Result  : data_t;
    signal Zero    : std_logic;

begin

    uut : entity work.ALU
        port map (
            A       => A,
            B       => B,
            ALU_Sel => ALU_Sel,
            Result  => Result,
            Zero    => Zero
        );

    stim_proc : process
    begin
        -- 1. ADD ("000"): x"03" + x"05" = x"08", Zero = '0'
        A       <= x"03";
        B       <= x"05";
        ALU_Sel <= "000";
        wait for 10 ns;
        assert Result = x"08" and Zero = '0'
            report "ERROR: Fallo en ADD x03 + x05" severity error;

        -- 2. SUB ("001"): x"08" - x"08" = x"00", Zero = '1'
        A       <= x"08";
        B       <= x"08";
        ALU_Sel <= "001";
        wait for 10 ns;
        assert Result = x"00" and Zero = '1'
            report "ERROR: Fallo en SUB x08 - x08 (Zero)" severity error;

        -- 3. AND ("010"): x"F0" and x"3C" = x"30"
        A       <= x"F0";
        B       <= x"3C";
        ALU_Sel <= "010";
        wait for 10 ns;
        assert Result = x"30" and Zero = '0'
            report "ERROR: Fallo en AND" severity error;

        -- 4. OR ("011"): x"F0" or x"3C" = x"FC"
        A       <= x"F0";
        B       <= x"3C";
        ALU_Sel <= "011";
        wait for 10 ns;
        assert Result = x"FC" and Zero = '0'
            report "ERROR: Fallo en OR" severity error;

        -- 5. XOR ("100"): x"F0" xor x"3C" = x"CC"
        A       <= x"F0";
        B       <= x"3C";
        ALU_Sel <= "100";
        wait for 10 ns;
        assert Result = x"CC" and Zero = '0'
            report "ERROR: Fallo en XOR" severity error;

        -- 6. NOT ("101"): not x"FF" = x"00", Zero = '1' (B no afecta)
        A       <= x"FF";
        B       <= x"55";
        ALU_Sel <= "101";
        wait for 10 ns;
        assert Result = x"00" and Zero = '1'
            report "ERROR: Fallo en NOT xFF" severity error;

        -- 7. INC ("110"): x"FF" + 1 -> x"00" (vuelta en 8 bits), Zero = '1'
        A       <= x"FF";
        ALU_Sel <= "110";
        wait for 10 ns;
        assert Result = x"00" and Zero = '1'
            report "ERROR: Fallo en INC desde xFF" severity error;

        -- 8. DEC ("111"): x"00" - 1 -> x"FF" (vuelta en 8 bits), Zero = '0'
        A       <= x"00";
        ALU_Sel <= "111";
        wait for 10 ns;
        assert Result = x"FF" and Zero = '0'
            report "ERROR: Fallo en DEC desde x00" severity error;

        report "OK: tb_ALU terminado sin errores" severity note;
        wait;
    end process;

end architecture sim;