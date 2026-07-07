library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity PIR is
  Port (clk         : in std_logic;
        reset       : in std_logic;
        sensor_i    : in std_logic;
        sensor_o    : out std_logic 
          );
end PIR;

architecture Behavioral of PIR is
signal sensor_ready_counter : integer range 0 to 1000000000 := 0;
signal prescaler :  integer range 0 to 4 := 0;
signal sensor_counter: integer range 0 to 200000 := 0;
type state_type is (START, LOW, BE_SURE, HIGH);
signal current_state : state_type := START;

begin
process(clk)
    begin
    if rising_edge(clk) then
        if reset = '1' then
            sensor_ready_counter <= 0;
            prescaler <= 0;         
            sensor_counter <= 0;
            sensor_o <= '0';        
            current_state <= START; 
        else
            case current_state is
                when START  =>
                    sensor_o <= '0'; 
                    if prescaler < 4 then
                        if (sensor_ready_counter < 1000000000) then
                            sensor_ready_counter <= sensor_ready_counter + 1;
                        else
                            prescaler <= prescaler + 1;
                            sensor_ready_counter <= 0; 
                        end if;
                    else
                        current_state <= LOW;
                    end if;
                    
                when LOW =>
                    sensor_o <= '0';         
                    sensor_counter <= 0;     
                    if sensor_i = '1' then
                        current_state <= BE_SURE;
                    end if;
                    
                when BE_SURE =>
                    sensor_o <= '0'; 
                    if sensor_i = '1' then
                        if sensor_counter < 200000 then
                            sensor_counter <= sensor_counter + 1;
                        else
                            current_state <= HIGH;
                        end if;
                    else
                        current_state <= LOW;
                    end if;
                    
                when HIGH =>
                    sensor_o <= '1'; 
                    if sensor_i = '0' then
                        current_state <= LOW;
                    end if;
                    
            end case;
        end if;
     end if;
 end process;
end Behavioral;