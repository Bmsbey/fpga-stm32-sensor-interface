library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity button_debouncer is
    Port (
        clk         : in std_logic;
        button_in   : in std_logic;
        trigger_out : out std_logic
    );
end button_debouncer;

architecture Behavioral of button_debouncer is
    constant DEBOUNCE_LIMIT : integer := 1000000;
    signal counter          : integer range 0 to DEBOUNCE_LIMIT := 0;
    
    signal button_sync0     : std_logic := '0';
    signal button_sync1     : std_logic := '0';
    
    signal button_debounced : std_logic := '0';
    signal button_prev      : std_logic := '0';

begin
    process(clk)
    begin
        if rising_edge(clk) then
            button_sync0 <= button_in;
            button_sync1 <= button_sync0;
            if (button_sync1 /= button_debounced) then
                counter <= counter + 1;
                if (counter = DEBOUNCE_LIMIT) then
                    button_debounced <= button_sync1;
                    counter <= 0;
                end if;
            else
                counter <= 0; 
            end if;
            button_prev <= button_debounced;
            if (button_debounced = '1' and button_prev = '0') then
                trigger_out <= '1';
            else
                trigger_out <= '0';
            end if;
        end if;
    end process;
end Behavioral;