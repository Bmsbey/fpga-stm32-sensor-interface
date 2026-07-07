library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity baud_rate_generator is
    Port(
        clk             : in std_logic;
        reset           : in std_logic;  
        baud_out        : out std_logic
    );
end baud_rate_generator;

architecture Behavioral of baud_rate_generator is 
    signal count : integer range 0 to 867 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then          
                count <= 0;
                baud_out <= '0';
            else
                if count = 867 then
                    count <= 0;         
                    baud_out <= '1';    
                else
                    count <= count + 1; 
                    baud_out <= '0';    
                end if;
            end if;
        end if;
    end process;
end Behavioral;