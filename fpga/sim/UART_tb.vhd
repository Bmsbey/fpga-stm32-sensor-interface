library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Testbench entity'si her zaman boştur
entity tb_UART is
end tb_UART;

architecture Behavioral of tb_UART is

    -- Test edilecek UART modülünü (UUT) çağırıyoruz
    component UART
        Port (
            clk       : in std_logic;
            baud_out  : in std_logic;
            trigger   : in std_logic;
            data_i    : in std_logic_vector(7 downto 0);
            reset     : in std_logic;
            UART_out  : out std_logic 
        );
    end component;

    -- UUT portlarına bağlanacak iç sinyaller (girişlere başlangıç değeri atandı)
    signal clk       : std_logic := '0';
    signal baud_out  : std_logic := '0';
    signal trigger   : std_logic := '0';
    signal data_i    : std_logic_vector(7 downto 0) := (others => '0');
    signal reset     : std_logic := '0';
    signal UART_out  : std_logic;

    -- Basys 3'ün 100 MHz clock periyodu (10 ns)
    constant clk_period : time := 10 ns;

begin

    -- UUT Port Map (Sinyalleri modüle bağlıyoruz)
    uut: UART Port Map (
        clk      => clk,
        baud_out => baud_out,
        trigger  => trigger,
        data_i   => data_i,
        reset    => reset,
        UART_out => UART_out
    );

    -- 1. CLOCK PROCESS: 100 MHz Ana saat sinyalini üretir (Sürekli çalışır)
    clk_process : process
    begin
        clk <= '0';
        wait for clk_period / 2;
        clk <= '1';
        wait for clk_period / 2;
    end process;

    -- 2. BAUD PROCESS: Baud Rate Generator'ı taklit eder (Sürekli çalışır)
    -- 115200 baud rate için 100 MHz clock'ta yaklaşık her 868 vuruşta bir tetiklenir
    baud_process : process
    begin
        baud_out <= '0';
        wait for clk_period * 867; -- 867 clock cycle bekle
        baud_out <= '1';           -- 1 clock cycle boyunca '1' yap
        wait for clk_period;
    end process;

    -- 3. STIMULUS PROCESS: Asıl test senaryomuzun çalıştığı yer
    stim_proc : process
    begin
        -- Sistemi Reset'le (Başlangıç durumunu garantiye al)
        reset <= '1';
        wait for 100 ns;
        reset <= '0';
        wait for 100 ns;

        -- Gönderilecek veriyi ayarla: ASCII 'A' harfi (01000001)
        data_i <= "01000001";
        
        -- UART'ı başlatmak için trigger sinyalini sadece 1 clock cycle boyunca '1' yap
        trigger <= '1';
        wait for clk_period;
        trigger <= '0';

        -- İletişimin bitmesini bekle
        -- 1 Start + 8 Data + 1 Stop = Toplam 10 bit. 
        -- Her bit yaklaşık 8.68 us sürüyor. Toplam süre yaklaşık 86.8 us.
        wait for 100 us; 
        
        -- Simülasyonu bitir
        wait;
    end process;

end Behavioral;