library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity UART is
  Port (clk         : in std_logic;
        baud_out    : in std_logic;
        trigger     : in std_logic;
        data_i      : in std_logic_vector(7 downto 0);
        reset       : in std_logic;
        UART_out    : out std_logic;
        TX_Ready    : out std_logic
  );
end UART;

architecture Behavioral of UART is
    signal bit_index: integer range 0 to 7 := 0;
    type state_type is (IDLE, START, DATA, STOP);
    signal current_state : state_type := IDLE;
begin
    process(clk, baud_out, trigger, reset) 
        begin
            if rising_edge(clk) then
                if reset = '1' then
                    current_state <= IDLE;
                else
                    case current_state is
                        when IDLE =>
                            UART_out <= '1';
                            TX_Ready <= '1';
                            if trigger = '1' then
                                current_state <= START;
                            end if;
                        when START =>
                            UART_out <= '0';
                            TX_Ready <= '0';
                            if baud_out = '1' then
                                current_state <= DATA;
                            end if;
                        when DATA =>
                            UART_out <= data_i(bit_index);
                            if baud_out = '1' then
                                if bit_index = 7 then
                                    current_state <= STOP;
                                    bit_index <= 0;
                                else 
                                    bit_index <= bit_index + 1;
                                end if;
                            end if;
                        when STOP =>
                            UART_out <= '1';
                            if baud_out = '1' then
                                current_state <= IDLE;
                            end if;
                    end case;
               end if;
           end if;
      end process;
end Behavioral;
