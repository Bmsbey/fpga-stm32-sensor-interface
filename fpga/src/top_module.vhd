library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_module is
  Port (clk, reset             : in std_logic;
        echo_1                 : in std_logic;
        echo_2                 : in std_logic;
        PIR_1                  : in std_logic;
        PIR_2                  : in std_logic;        
        trig_out_1             : out std_logic;
        trig_out_2             : out std_logic;
        UART_out               : out std_logic        
  );
end top_module;

architecture Behavioral of top_module is
    signal baud_tick_wire : std_logic;
    signal tx_ready_wire  : std_logic;
    signal sensor_ready_wire_1 : std_logic;
    signal sensor_ready_wire_2 : std_logic;
    signal uart_data_in   : std_logic_vector(7 downto 0);
    signal uart_trigger   : std_logic := '0';
    signal char_index     : integer range 0 to 3 := 0;
    type string_state_type is (SEND_PIR, WAIT_BUSY_PIR, WAIT_TX_PIR, START_S1, WAIT_S1, SEND_S1, WAIT_BUSY_1, WAIT_TX_1, DELAY_BETWEEN, START_S2, WAIT_S2, SEND_S2, CYCLE_DELAY, WAIT_BUSY_2, WAIT_TX_2);
    signal string_state : string_state_type := SEND_PIR;
    signal sensor_data_1 : std_logic_vector(15 downto 0);
    signal sensor_data_2 : std_logic_vector(15 downto 0);
    signal start_1 : std_logic;
    signal start_2 : std_logic;
    signal delay_bet : integer range 0 to 6000000 := 0;
    signal delay_cyc : integer range 0 to 5000000 := 0;
    signal baud_reset : std_logic;
    signal sensor_o_1: std_logic;
    signal sensor_o_2: std_logic;
    

    
begin
    baud_reset <= reset or uart_trigger;
    baud_rate_gen: entity work.baud_rate_generator
        port map(clk => clk,
                 reset    => baud_reset,
                 baud_out => baud_tick_wire);
    UART_m : entity work.UART
        port map(clk => clk,
                 reset => reset,
                 baud_out => baud_tick_wire,
                 trigger => uart_trigger,
                 data_i => uart_data_in,
                 TX_Ready => tx_ready_wire,
                 UART_out => UART_out);

    ultrasonik_1: entity work.ultrasonic_sensor
    port map(
        clk         => clk,
        reset       => reset,
        echo        => echo_1,
        trig        => trig_out_1,
        distance    => sensor_data_1,
        start       => start_1,
        data_ready  => sensor_ready_wire_1
        );
        
        ultrasonik_2: entity work.ultrasonic_sensor
    port map(
        clk         => clk,
        reset       => reset,
        echo        => echo_2,
        trig        => trig_out_2,
        distance    => sensor_data_2,
        start       => start_2,
        data_ready  => sensor_ready_wire_2
        );
        
        PIRs_1 : entity work.PIR
    port map(
        clk         => clk,
        reset       => reset,
        sensor_i    => PIR_1,
        sensor_o    => sensor_o_1
        );
        
        PIRs_2  : entity work.PIR
     port map(
        clk         => clk,
        reset       => reset,
        sensor_i    => PIR_2,
        sensor_o    => sensor_o_2
        );
        
        
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                string_state <= START_S1;
                char_index <= 0;
                uart_trigger <= '0';
                start_1 <= '0';
                start_2 <= '0';
                delay_bet <= 0;
                delay_cyc <= 0;
                uart_data_in <= (others => '0');
            else
                case string_state is
                    when SEND_PIR =>
                        if sensor_o_1 = '1' and sensor_o_2 = '1' then
                            uart_data_in <= x"11";
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_PIR;
                        elsif sensor_o_1 = '1' and sensor_o_2 = '0' then
                            uart_data_in <= x"10";
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_PIR;
                        elsif sensor_o_1 = '0' and sensor_o_2 = '1' then
                            uart_data_in <= x"01";
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_PIR;
                        else
                            uart_data_in <= x"00";
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_PIR;
                        end if;
                    when WAIT_BUSY_PIR =>
                    uart_trigger <= '0'; 
                        if tx_ready_wire = '0' then 
                            string_state <= WAIT_TX_PIR;
                        end if;
                    when WAIT_TX_PIR =>
                        if tx_ready_wire = '1' then
                                string_state <= START_S1;
                            end if; 
                    when START_S1 =>
                        uart_trigger <= '0';
                        start_1 <= '1';
                        start_2 <= '0';
                        string_state <= WAIT_S1;
                    when WAIT_S1 =>
                    uart_trigger <= '0';
                    start_1 <= '0';
                    start_2 <= '0';
                    if sensor_ready_wire_1 = '1' then
                        char_index <= 0;
                        string_state <= SEND_S1;
                    end if;
                    when SEND_S1 =>
                        if char_index = 0 then
                            uart_data_in <= x"02";
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_1;                           
                        elsif char_index = 1 then
                            uart_data_in <= sensor_data_1(15 downto 8);
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_1;
                        elsif char_index = 2 then
                            uart_data_in <= sensor_data_1(7 downto 0);
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_1;
                        else
                            string_state <= DELAY_BETWEEN;
                        end if;
                    when WAIT_BUSY_1 =>
                        uart_trigger <= '0'; 
                        if tx_ready_wire = '0' then 
                            string_state <= WAIT_TX_1;
                        end if;    
                    when WAIT_TX_1 =>
                        if tx_ready_wire = '1' then
                            char_index <= char_index + 1;
                            string_state <= SEND_S1;
                        end if;
                    when DELAY_BETWEEN =>
                        if delay_bet = 6000000 - 1 then
                            delay_bet <= 0;
                            string_state <= START_S2;
                        else
                            delay_bet <= delay_bet + 1;
                            end if;
                    when START_S2 =>
                        uart_trigger <= '0';
                        start_1 <= '0';
                        start_2 <= '1';
                        string_state <= WAIT_S2;
                    when WAIT_S2 =>
                    uart_trigger <= '0';
                    start_1 <= '0';
                    start_2 <= '0';
                    if sensor_ready_wire_2 = '1' then
                        char_index <= 0;
                        string_state <= SEND_S2;
                    end if;
                    when SEND_S2 =>
                        if char_index = 0 then
                            uart_data_in <= x"03";
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_2;                           
                        elsif char_index = 1 then
                            uart_data_in <= sensor_data_2(15 downto 8);
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_2;
                        elsif char_index = 2 then
                            uart_data_in <= sensor_data_2(7 downto 0);
                            uart_trigger <= '1';
                            string_state <= WAIT_BUSY_2;
                        else
                            string_state <= CYCLE_DELAY;
                        end if;
                    when WAIT_BUSY_2 =>
                        uart_trigger <= '0'; 
                        if tx_ready_wire = '0' then 
                            string_state <= WAIT_TX_2;
                        end if;    
                    when WAIT_TX_2 =>
                        if tx_ready_wire = '1' then
                            char_index <= char_index + 1;
                            string_state <= SEND_S2;
                        end if;
                    when CYCLE_DELAY =>
                        if delay_cyc = 5000000 - 1 then
                            delay_cyc <= 0;
                            string_state <= SEND_PIR;

                        else
                            delay_cyc <= delay_cyc + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
