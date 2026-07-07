library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ultrasonic_sensor is
  Port (clk         : in std_logic;
        echo        : in std_logic;
        reset       : in std_logic;
        start       : in std_logic;
        trig        : out std_logic;
        data_ready : out std_logic; 
        distance    : out std_logic_vector(15 downto 0)
  );
end ultrasonic_sensor;

architecture Behavioral of ultrasonic_sensor is
signal time_trig: integer range 0 to 1000 := 0;
signal echo_time: integer := 0;
signal distance_reg : integer := 0;
signal echo_increaser : integer range 0 to 5800 := 0;
signal wait_echo_counter : integer range 0 to 3000000 := 0;
type state_type is (IDLE, TRIGGER, WAIT_ECHO, MEASURE);
signal current_state : state_type := IDLE;
begin
    distance <= std_logic_vector(to_unsigned(distance_reg, 16));
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                current_state <= IDLE;
                wait_echo_counter <= 0;
                trig <= '0';
                data_ready <= '0';
                time_trig <= 0;
                echo_time <= 0;
                echo_increaser <= 0;
                distance_reg <= 0;
            else
                case current_state is
                    when IDLE =>
                        trig <= '0';
                        wait_echo_counter <= 0;
                        data_ready <= '0';
                        echo_time <= 0;
                        echo_increaser <= 0;
                        time_trig <= 0;
                        if start = '1' then
                           current_state <= TRIGGER;
                        end if;
                    when TRIGGER =>
                        if time_trig < 1000 then
                            trig <= '1';
                            time_trig <= time_trig + 1;
                        else
                            current_state <= WAIT_ECHO;
                            trig <= '0';
                            time_trig <= 0;
                        end if;
                    when WAIT_ECHO =>
                        if echo = '1' then
                            wait_echo_counter <= 0;
                            current_state <= MEASURE;
                    
                        elsif wait_echo_counter < 3000000 then
                            wait_echo_counter <= wait_echo_counter + 1;
                    
                        else
                            distance_reg <= 400;
                            data_ready <= '1';
                            wait_echo_counter <= 0;
                            current_state <= IDLE;
                        end if;
                    when MEASURE =>
                        if echo = '1' then 
                                if echo_time > 400 then
                                distance_reg <= 400; 
                                data_ready <= '1';
                                current_state <= IDLE;
                            else
                                if echo_increaser < 5799 then
                                    echo_increaser <= echo_increaser + 1;
                                else
                                    echo_time <= echo_time + 1;
                                    echo_increaser <= 0;
                                end if;
                            end if;
                            
                        else
                            distance_reg <= echo_time;
                            data_ready <= '1';
                            current_state <= IDLE;
                        end if;
                    end case;
                 end if;
            end if;            
    end process;
end Behavioral;
