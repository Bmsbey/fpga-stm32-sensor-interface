library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library STD;
use STD.ENV.ALL;

entity tb_UART_TX is
end tb_UART_TX;

architecture sim of tb_UART_TX is

    constant CLK_PERIOD : time := 10 ns;       -- 100 MHz
    constant BAUD_DIV   : integer := 868;      -- senin baud generator sayımın
    constant BIT_TIME   : time := CLK_PERIOD * BAUD_DIV;

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '1';

    signal baud_out   : std_logic;
    signal baud_reset : std_logic;

    signal trigger    : std_logic := '0';
    signal data_i     : std_logic_vector(7 downto 0) := (others => '0');
    signal UART_out   : std_logic;
    signal TX_Ready   : std_logic;

    -- BUNU DEĞİŞTİREREK TEST ET:
    -- true  => baud counter her trigger'da resetlenir, yani senin şu anki mantık
    -- false => baud counter sadece sistem resetinde resetlenir
    constant USE_TRIGGER_BAUD_RESET : boolean := true;

begin

    clk <= not clk after CLK_PERIOD / 2;

    baud_reset <= reset or trigger when USE_TRIGGER_BAUD_RESET else reset;

    baud_gen_inst : entity work.baud_rate_generator
        port map(
            clk      => clk,
            reset    => baud_reset,
            baud_out => baud_out
        );

    uart_inst : entity work.UART
        port map(
            clk      => clk,
            reset    => reset,
            baud_out => baud_out,
            trigger  => trigger,
            data_i   => data_i,
            TX_Ready => TX_Ready,
            UART_out => UART_out
        );

    -- Byte gönderme procedure'ü
    procedure_send : process
        procedure send_byte(constant b : in std_logic_vector(7 downto 0)) is
        begin
            data_i  <= b;
            trigger <= '1';

            wait until rising_edge(clk);

            trigger <= '0';
        end procedure;

        procedure expect_uart_byte(constant expected : in std_logic_vector(7 downto 0)) is
        begin
            -- Start bit düşüşünü bekle
            wait until UART_out = '0';

            -- Start bit'in ortasına git
            wait for BIT_TIME / 2;

            assert UART_out = '0'
                report "START BIT HATALI"
                severity error;

            -- Data bitleri LSB first gelir
            for i in 0 to 7 loop
                wait for BIT_TIME;

                assert UART_out = expected(i)
                    report "DATA BIT HATALI. Bit index = " & integer'image(i)
                    severity error;
            end loop;

            -- Stop bit
            wait for BIT_TIME;

            assert UART_out = '1'
                report "STOP BIT HATALI"
                severity error;

            -- Biraz güvenli boşluk
            wait for BIT_TIME / 2;
        end procedure;

    begin
        -- Reset
        reset <= '1';
        wait for 20 * CLK_PERIOD;
        reset <= '0';

        wait for 20 * CLK_PERIOD;

        -- Counter'ı bilerek garip bir faza getiriyoruz.
        -- Eğer USE_TRIGGER_BAUD_RESET = false olursa bazı byte'larda hata görebilirsin.
        wait for 800 * CLK_PERIOD;

        report "TEST 1: 0x55 gönderiliyor";
        send_byte(x"55");
        expect_uart_byte(x"55");

        wait until TX_Ready = '1';
        wait for 123 * CLK_PERIOD;

        report "TEST 2: 0xAA gönderiliyor";
        send_byte(x"AA");
        expect_uart_byte(x"AA");

        wait until TX_Ready = '1';
        wait for 317 * CLK_PERIOD;

        report "TEST 3: 0x02 gönderiliyor";
        send_byte(x"02");
        expect_uart_byte(x"02");

        wait until TX_Ready = '1';
        wait for 555 * CLK_PERIOD;

        report "TEST 4: 0x00 gönderiliyor";
        send_byte(x"00");
        expect_uart_byte(x"00");

        wait until TX_Ready = '1';
        wait for 731 * CLK_PERIOD;

        report "TEST 5: 0x64 gönderiliyor";
        send_byte(x"64");
        expect_uart_byte(x"64");

        wait until TX_Ready = '1';
        wait for 1000 * CLK_PERIOD;

        report "UART TEST PASSED";
    end process;

end sim;